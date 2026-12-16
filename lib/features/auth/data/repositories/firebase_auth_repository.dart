import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/failure_mapper.dart';
import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/core/network/auth/auth_tokens.dart';
import 'package:mobile_flutter_core/core/network/auth/session_manager.dart';
import 'package:mobile_flutter_core/core/network/auth/token_storage.dart';
import 'package:mobile_flutter_core/features/auth/domain/entities/user.dart';
import 'package:mobile_flutter_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Firebase Authentication: email/password, Google, Apple.
///
/// Sau khi đăng nhập, Firebase ID token được lưu vào [TokenStorage] để
/// AuthInterceptor gửi lên API (backend xác minh bằng Firebase Admin SDK).
/// Hết hạn thì `FirebaseTokenRefresher` lấy token mới.
class FirebaseAuthRepository implements AuthRepository, SocialSignIn {
  new({
    required this._auth,
    required this._tokens,
    required this._session,
    GoogleSignIn? googleSignIn,
  }) : _google = googleSignIn ?? GoogleSignIn.instance;

  final fb.FirebaseAuth _auth;
  final TokenStorage _tokens;
  final SessionManager _session;
  final GoogleSignIn _google;
  Future<void>? _googleReady;

  @override
  Set<SocialProvider> get availableProviders => {
    SocialProvider.google,
    if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS)
      SocialProvider.apple,
  };

  @override
  Future<Result<User?>> restoreSession() => _guard(() async {
    final user = _auth.currentUser ?? await _auth.authStateChanges().first;
    if (user == null) return null;
    await _saveTokens(user);
    return _toEntity(user);
  });

  @override
  Future<Result<User>> login({
    required String username,
    required String password,
  }) => _guard(() async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: username.trim(),
      password: password,
    );
    return await _signedIn(credential.user);
  });

  @override
  Future<Result<void>> register(RegisterParams params) => _guard(() async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: params.email,
      password: params.password,
    );
    await credential.user?.updateDisplayName(
      '${params.firstName} ${params.lastName}'.trim(),
    );
    // Firebase tự đăng nhập sau khi tạo tài khoản. Domain quy định đăng ký
    // không tự đăng nhập, nên đăng xuất ngay.
    await _auth.signOut();
  });

  @override
  Future<Result<User>> signInWith(SocialProvider provider) => _guard(() async {
    final credential = switch (provider) {
      SocialProvider.google => await _googleCredential(),
      SocialProvider.apple => await _appleCredential(),
    };
    final result = await _auth.signInWithCredential(credential);
    return await _signedIn(result.user);
  });

  @override
  Future<void> logout() async {
    try {
      await _auth.signOut();
      if (_googleReady != null) await _google.signOut();
    } on Object {
      // Đăng xuất phía SDK lỗi vẫn phải xoá dữ liệu cục bộ.
    }
    await _session.logout();
  }

  @override
  Stream<SessionEndReason> get sessionEnded => _session.events.map(
    (event) => switch (event) {
      SessionEvent.expired => SessionEndReason.expired,
      SessionEvent.loggedOut => SessionEndReason.loggedOut,
    },
  );

  Future<User> _signedIn(fb.User? user) async {
    if (user == null) {
      throw const UnauthorizedFailure(message: 'Firebase returned no user');
    }
    await _saveTokens(user);
    return _toEntity(user);
  }

  Future<void> _saveTokens(fb.User user) async {
    final idToken = await user.getIdToken();
    if (idToken == null) {
      throw const UnauthorizedFailure(message: 'Empty Firebase ID token');
    }
    await _tokens.save(
      AuthTokens(accessToken: idToken, refreshToken: user.refreshToken ?? ''),
    );
  }

  /// Google Sign-In 7: phải `initialize` một lần trước khi dùng. Trên Android
  /// cần `default_web_client_id` (sinh từ google-services.json).
  Future<fb.AuthCredential> _googleCredential() async {
    await (_googleReady ??= _google.initialize());
    if (!_google.supportsAuthenticate()) {
      throw const UnknownFailure(message: 'Google Sign-In not supported here');
    }
    try {
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      return fb.GoogleAuthProvider.credential(idToken: idToken);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const CancelledFailure(message: 'Google sign-in cancelled');
      }
      rethrow;
    }
  }

  /// Sign in with Apple, có nonce để chống replay (theo hướng dẫn Firebase).
  Future<fb.AuthCredential> _appleCredential() async {
    final rawNonce = _randomNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();
    try {
      final apple = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );
      return fb.OAuthProvider('apple.com').credential(
        idToken: apple.identityToken,
        rawNonce: rawNonce,
        accessToken: apple.authorizationCode,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw const CancelledFailure(message: 'Apple sign-in cancelled');
      }
      rethrow;
    }
  }

  static String _randomNonce([int length = 32]) {
    const chars =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }

  static User _toEntity(fb.User user) {
    final parts = (user.displayName ?? '').trim().split(RegExp(r'\s+'));
    final email = user.email ?? '';
    return User(
      id: user.uid,
      username: email.isNotEmpty ? email.split('@').first : user.uid,
      email: email,
      firstName: parts.isNotEmpty ? parts.first : '',
      lastName: parts.length > 1 ? parts.sublist(1).join(' ') : '',
      avatarUrl: user.photoURL,
    );
  }

  /// Đổi lỗi Firebase Auth thành [Failure] mà UI đã biết cách hiển thị.
  static Future<Result<T>> _guard<T>(Future<T> Function() body) async {
    try {
      return Success(await body());
    } on fb.FirebaseAuthException catch (e, stack) {
      return Err(_mapAuthError(e, stack));
    } on Object catch (error, stack) {
      return Err(mapExceptionToFailure(error, stack));
    }
  }

  static Failure _mapAuthError(fb.FirebaseAuthException e, StackTrace stack) {
    return switch (e.code) {
      'network-request-failed' => NetworkFailure(
        message: e.message,
        cause: e,
        stackTrace: stack,
      ),
      // Sai thông tin đăng nhập: LoginPage hiện "sai tên đăng nhập/mật khẩu".
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' ||
      'invalid-email' => ServerFailure(
        statusCode: 400,
        errorCode: e.code,
        message: e.message,
        cause: e,
        stackTrace: stack,
      ),
      'email-already-in-use' => ServerFailure(
        statusCode: 409,
        errorCode: e.code,
        message: e.message,
        cause: e,
        stackTrace: stack,
      ),
      'user-disabled' || 'user-token-expired' => UnauthorizedFailure(
        message: e.message,
        cause: e,
        stackTrace: stack,
      ),
      _ => ServerFailure(
        errorCode: e.code,
        message: e.message,
        cause: e,
        stackTrace: stack,
      ),
    };
  }
}
