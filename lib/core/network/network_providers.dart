import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mobile_flutter_core/core/config/flavor_config.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';
import 'package:mobile_flutter_core/core/firebase/firebase_setup.dart';
import 'package:mobile_flutter_core/core/firebase/firebase_token_refresher.dart';
import 'package:mobile_flutter_core/core/logging/app_logger.dart';
import 'package:mobile_flutter_core/core/network/api_client.dart';
import 'package:mobile_flutter_core/core/network/auth/auth_interceptor.dart';
import 'package:mobile_flutter_core/core/network/auth/session_manager.dart';
import 'package:mobile_flutter_core/core/network/auth/token_refresher.dart';
import 'package:mobile_flutter_core/core/network/auth/token_storage.dart';
import 'package:mobile_flutter_core/core/network/cache/cache_policy.dart';
import 'package:mobile_flutter_core/core/network/cache/drift_cache_store.dart';
import 'package:mobile_flutter_core/core/network/cache/http_cache_key.dart';
import 'package:mobile_flutter_core/core/network/cache/http_cache_manager.dart';
import 'package:mobile_flutter_core/core/network/cache/offline_first_sync.dart';
import 'package:mobile_flutter_core/core/network/interceptors/error_interceptor.dart';
import 'package:mobile_flutter_core/core/network/interceptors/retry.dart';
import 'package:mobile_flutter_core/core/network/security/certificate_pinning.dart';
import 'package:mobile_flutter_core/core/storage/key_value_store.dart';
import 'package:mobile_flutter_core/core/storage/secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

part 'network_providers.g.dart';

const _connectTimeout = Duration(seconds: 15);
const _transferTimeout = Duration(seconds: 30);

@Riverpod(keepAlive: true)
TokenStorage tokenStorage(Ref ref) {
  final storage = TokenStorage(ref.watch(secureStorageProvider));
  ref.onDispose(storage.dispose);
  return storage;
}

@Riverpod(keepAlive: true)
SessionManager sessionManager(Ref ref) {
  final manager = SessionManager(
    tokens: ref.watch(tokenStorageProvider),
    database: ref.watch(appDatabaseProvider),
    preferences: ref.watch(keyValueStoreProvider),
    talker: ref.watch(talkerProvider),
  );
  ref.onDispose(manager.dispose);
  return manager;
}

@Riverpod(keepAlive: true)
CacheStore httpCacheStore(Ref ref) =>
    DriftCacheStore(ref.watch(httpCacheDaoProvider));

@Riverpod(keepAlive: true)
CacheOptions httpCacheOptions(Ref ref) => CacheOptions(
  store: ref.watch(httpCacheStoreProvider),
  keyBuilder: HttpCacheKey.build,
  maxStale: HttpCacheConfig.defaultMaxStale,
);

@Riverpod(keepAlive: true)
HttpCacheManager httpCacheManager(Ref ref) => HttpCacheManager(
  ref.watch(httpCacheStoreProvider),
  ref.watch(httpCacheDaoProvider),
  baseUrl: ref.watch(flavorConfigProvider).env.apiBaseUrl,
);

@Riverpod(keepAlive: true)
OfflineFirstSync offlineFirstSync(Ref ref) =>
    OfflineFirstSync(ref.watch(syncMetadataDaoProvider));

/// Dio không có AuthInterceptor/cache, chỉ dùng để gọi refresh token.
@Riverpod(keepAlive: true)
Dio refreshDio(Ref ref) {
  final config = ref.watch(flavorConfigProvider);
  final dio = _createDio(config);
  if (config.enableNetworkLogs) {
    dio.interceptors.add(_logger(ref));
  }
  ref.onDispose(dio.close);
  return dio;
}

/// REST: `POST /auth/refresh`. Firebase Auth: lấy Firebase ID token mới.
@Riverpod(keepAlive: true)
TokenRefresher tokenRefresher(Ref ref) {
  final useFirebase =
      ref.watch(flavorConfigProvider).authBackend == AuthBackend.firebase &&
      ref.watch(firebaseEnabledProvider);
  return useFirebase
      ? FirebaseTokenRefresher(FirebaseAuth.instance)
      : DioTokenRefresher(ref.watch(refreshDioProvider));
}

/// Dio chính của app. Thứ tự interceptor:
/// Auth → Cache → Retry → Error → TalkerDioLogger (chỉ khi bật network log).
///
/// Dio chạy `onRequest` lẫn `onError` theo đúng thứ tự này, nên:
/// - 401 được Auth xử lý (refresh + gửi lại) trước tiên.
/// - Lỗi mạng với `networkFirst` được Cache trả bản cache trước khi retry.
/// - Retry gửi lại qua toàn bộ chuỗi (`dio.fetch`), nên token luôn mới.
/// - Error đổi lỗi còn lại thành `AppException`.
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final config = ref.watch(flavorConfigProvider);
  final talker = ref.watch(talkerProvider);
  final dio = _createDio(config);

  dio.interceptors.addAll([
    AuthInterceptor(
      dio: dio,
      tokens: ref.watch(tokenStorageProvider),
      refresher: ref.watch(tokenRefresherProvider),
      onSessionExpired: () => ref.read(sessionManagerProvider).expire(),
    ),
    DioCacheInterceptor(options: ref.watch(httpCacheOptionsProvider)),
    buildRetryInterceptor(dio, log: talker.debug),
    ErrorInterceptor(),
    if (config.enableNetworkLogs) _logger(ref),
  ]);

  ref.onDispose(dio.close);
  return dio;
}

@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) => ApiClient(
  ref.watch(dioProvider),
  cacheOptions: ref.watch(httpCacheOptionsProvider),
  cacheStore: ref.watch(httpCacheStoreProvider),
);

Dio _createDio(FlavorConfig config) {
  final dio = Dio(
    BaseOptions(
      baseUrl: config.env.apiBaseUrl,
      connectTimeout: _connectTimeout,
      sendTimeout: _transferTimeout,
      receiveTimeout: _transferTimeout,
      headers: {'Accept': 'application/json', 'x-api-key': config.env.apiKey},
    ),
  );
  if (config.enableCertificatePinning) {
    dio.httpClientAdapter = pinnedHttpClientAdapter(config.certificatePins);
  }
  return dio;
}

TalkerDioLogger _logger(Ref ref) => TalkerDioLogger(
  talker: ref.read(talkerProvider),
  settings: const TalkerDioLoggerSettings(
    printRequestHeaders: true,
    printResponseTime: true,
    hiddenHeaders: {'authorization', 'x-api-key'},
  ),
);
