import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:mobile_flutter_core/core/network/cache/cache_policy.dart';
import 'package:mobile_flutter_core/core/network/cache/http_cache_key.dart';

/// Lớp mỏng trên [Dio], cho phép chọn [AppCachePolicy] theo từng request.
///
/// Retrofit service (Phase 6) dùng thẳng [dio] và truyền policy qua
/// `@Extras` / `cachePolicyOptions`.
class ApiClient {
  new(this.dio, {required this._cacheOptions, required this._cacheStore});

  final Dio dio;
  final CacheOptions _cacheOptions;
  final CacheStore _cacheStore;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    AppCachePolicy policy = AppCachePolicy.standard,
    Duration? maxStale,
    Options? options,
    CancelToken? cancelToken,
  }) {
    assert(
      policy != AppCachePolicy.staleWhileRevalidate,
      'Dùng getStaleWhileRevalidate() cho staleWhileRevalidate.',
    );
    return dio.get<T>(
      path,
      queryParameters: query,
      cancelToken: cancelToken,
      options: _withPolicy(policy, maxStale, options),
    );
  }

  /// Phát bản cache (nếu còn trong `maxStale`) ngay lập tức, sau đó phát bản
  /// mới từ mạng. Lỗi mạng bị bỏ qua nếu đã phát được bản cache.
  Stream<Response<T>> getStaleWhileRevalidate<T>(
    String path, {
    Map<String, dynamic>? query,
    Duration? maxStale,
    Options? options,
    CancelToken? cancelToken,
  }) async* {
    final request = RequestOptions(
      baseUrl: dio.options.baseUrl,
      path: path,
      queryParameters: query,
      responseType: options?.responseType ?? ResponseType.json,
    );
    Response<T>? cached;
    try {
      final entry = await _cacheStore.get(HttpCacheKey.build(url: request.uri));
      if (entry != null && !entry.isStaled()) {
        cached = _typed<T>(entry.toResponse(request));
      }
    } on Object {
      // Cache là best-effort: lỗi đọc cache thì đi thẳng ra mạng.
      cached = null;
    }
    if (cached != null) yield cached;

    try {
      yield await dio.get<T>(
        path,
        queryParameters: query,
        cancelToken: cancelToken,
        options: _merge(
          options,
          _cacheOptions
              .copyWith(
                policy: CachePolicy.refreshForceCache,
                maxStale: maxStale ?? HttpCacheConfig.defaultMaxStale,
              )
              .toExtra(),
        ),
      );
    } on DioException {
      if (cached == null) rethrow;
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Options? options,
    CancelToken? cancelToken,
  }) => dio.post<T>(
    path,
    data: data,
    queryParameters: query,
    cancelToken: cancelToken,
    options: _withPolicy(AppCachePolicy.networkOnly, null, options),
  );

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Options? options,
    CancelToken? cancelToken,
  }) => dio.put<T>(
    path,
    data: data,
    queryParameters: query,
    cancelToken: cancelToken,
    options: _withPolicy(AppCachePolicy.networkOnly, null, options),
  );

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Options? options,
    CancelToken? cancelToken,
  }) => dio.patch<T>(
    path,
    data: data,
    queryParameters: query,
    cancelToken: cancelToken,
    options: _withPolicy(AppCachePolicy.networkOnly, null, options),
  );

  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Options? options,
    CancelToken? cancelToken,
  }) => dio.delete<T>(
    path,
    data: data,
    queryParameters: query,
    cancelToken: cancelToken,
    options: _withPolicy(AppCachePolicy.networkOnly, null, options),
  );

  Options _withPolicy(
    AppCachePolicy policy,
    Duration? maxStale,
    Options? options,
  ) => cachePolicyOptions(
    policy,
    _cacheOptions,
    maxStale: maxStale,
    options: options,
  );

  static Options _merge(Options? options, Map<String, dynamic> extra) =>
      (options ?? Options()).copyWith(extra: {...?options?.extra, ...extra});

  static Response<T> _typed<T>(Response<dynamic> r) => Response<T>(
    data: r.data as T?,
    headers: r.headers,
    statusCode: r.statusCode,
    extra: r.extra,
    requestOptions: r.requestOptions,
  );
}
