import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:mobile_flutter_core/core/config/flavor_config.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/failure_mapper.dart';
import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/core/firebase/firebase_setup.dart';
import 'package:mobile_flutter_core/core/network/auth/auth_tokens.dart';
import 'package:mobile_flutter_core/core/network/auth/session_manager.dart';
import 'package:mobile_flutter_core/core/network/auth/token_storage.dart';
import 'package:mobile_flutter_core/core/network/cache/cache_policy.dart';
import 'package:mobile_flutter_core/core/network/network_providers.dart';
import 'package:mobile_flutter_core/core/storage/key_value_store.dart';
import 'package:mobile_flutter_core/features/auth/data/datasources/auth_api.dart';
import 'package:mobile_flutter_core/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:mobile_flutter_core/features/auth/data/dtos/auth_dtos.dart';
import 'package:mobile_flutter_core/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:mobile_flutter_core/features/auth/domain/entities/user.dart';
import 'package:mobile_flutter_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_repository_impl.g.dart';

class AuthRepositoryImpl implements AuthRepository {
  new({
    required this._api,
    required this._tokens,
    required this._local,
    required this._session,
    required CacheOptions cacheOptions,
  }) : _noCache = cacheOptionsFor(
         AppCachePolicy.networkOnly,
         cacheOptions,
       ).toExtra();

  final AuthApi _api;
  final TokenStorage _tokens;
  final AuthLocalDataSource _local;
  final SessionManager _session;
  final Map<String, dynamic> _noCache;

  @override
  Future<Result<User?>> restoreSession() => guard(() async {
    if (await _tokens.read() == null) return null;

    final remote = await guard(() => _api.me(_noCache));
    switch (remote) {
      case Success(:final value):
        await _local.saveUser(value);
        return value.toEntity();
      // Refresh token bị từ chối: AuthInterceptor đã gọi
      // SessionManager.expire() và xoá dữ liệu.
      case Err(failure: UnauthorizedFailure()):
        return null;
      // Mất mạng / server lỗi: vẫn vào app bằng user đã lưu.
      case Err(:final failure):
        final cached = await _local.readUser();
        if (cached == null) throw failure;
        return cached.toEntity();
    }
  });

  @override
  Future<Result<User>> login({
    required String username,
    required String password,
  }) => guard(() async {
    final res = await _api.login(
      LoginRequestDto(username: username, password: password),
    );
    await _tokens.save(
      AuthTokens(accessToken: res.accessToken, refreshToken: res.refreshToken),
    );
    await _local.saveUser(res.user);
    return res.user.toEntity();
  });

  @override
  Future<Result<void>> register(RegisterParams params) => guard(() async {
    await _api.register(
      RegisterRequestDto(
        firstName: params.firstName,
        lastName: params.lastName,
        username: params.username,
        email: params.email,
        password: params.password,
      ),
    );
  });

  @override
  Future<void> logout() => _session.logout();

  @override
  Stream<SessionEndReason> get sessionEnded => _session.events.map(
    (event) => switch (event) {
      SessionEvent.expired => SessionEndReason.expired,
      SessionEvent.loggedOut => SessionEndReason.loggedOut,
    },
  );
}

extension on UserDto {
  User toEntity() => User(
    id: '$id',
    username: username,
    email: email,
    firstName: firstName,
    lastName: lastName,
    avatarUrl: image,
  );
}

/// REST (mặc định) hoặc Firebase Auth, theo `FlavorConfig.authBackend`.
/// Chọn Firebase nhưng Firebase chưa cấu hình thì dùng REST.
@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  final useFirebase =
      ref.watch(flavorConfigProvider).authBackend == AuthBackend.firebase &&
      ref.watch(firebaseEnabledProvider);
  if (useFirebase) {
    return FirebaseAuthRepository(
      auth: fb.FirebaseAuth.instance,
      tokens: ref.watch(tokenStorageProvider),
      session: ref.watch(sessionManagerProvider),
    );
  }
  return AuthRepositoryImpl(
    api: AuthApi(ref.watch(dioProvider)),
    tokens: ref.watch(tokenStorageProvider),
    local: AuthLocalDataSource(ref.watch(keyValueStoreProvider)),
    session: ref.watch(sessionManagerProvider),
    cacheOptions: ref.watch(httpCacheOptionsProvider),
  );
}

/// `null` khi backend không hỗ trợ đăng nhập mạng xã hội (REST).
@Riverpod(keepAlive: true)
SocialSignIn? socialSignIn(Ref ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository is SocialSignIn ? repository as SocialSignIn : null;
}

/// `true` khi đăng nhập bằng email (Firebase), `false` khi bằng username.
@Riverpod(keepAlive: true)
bool authUsesEmail(Ref ref) =>
    ref.watch(authRepositoryProvider) is FirebaseAuthRepository;
