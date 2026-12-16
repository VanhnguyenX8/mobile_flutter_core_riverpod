import 'package:firebase_auth/firebase_auth.dart';
import 'package:mobile_flutter_core/core/error/app_exception.dart';
import 'package:mobile_flutter_core/core/network/auth/auth_tokens.dart';
import 'package:mobile_flutter_core/core/network/auth/token_refresher.dart';

/// Refresh khi dùng Firebase Auth: access token gửi lên API là Firebase ID
/// token. Firebase SDK tự giữ refresh token, nên chỉ cần ép lấy ID token mới.
class FirebaseTokenRefresher implements TokenRefresher {
  new(this._auth);

  final FirebaseAuth _auth;

  static const _sessionGoneCodes = {
    'user-token-expired',
    'user-disabled',
    'user-not-found',
    'invalid-user-token',
  };

  @override
  Future<AuthTokens> refresh(String refreshToken) async {
    final user = _auth.currentUser;
    if (user == null) throw const UnauthorizedException('No Firebase user');
    try {
      final idToken = await user.getIdToken(true);
      if (idToken == null) {
        throw const UnauthorizedException('Empty Firebase ID token');
      }
      return AuthTokens(
        accessToken: idToken,
        refreshToken: user.refreshToken ?? refreshToken,
      );
    } on FirebaseAuthException catch (e) {
      if (_sessionGoneCodes.contains(e.code)) {
        throw UnauthorizedException('Firebase session ended (${e.code})');
      }
      if (e.code == 'network-request-failed') {
        throw NetworkException('Firebase token refresh: ${e.message}');
      }
      rethrow;
    }
  }
}
