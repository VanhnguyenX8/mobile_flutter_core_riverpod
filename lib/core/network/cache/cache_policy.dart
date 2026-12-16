import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

/// Policy cache chọn theo từng endpoint / request.
enum AppCachePolicy {
  /// Luôn gọi mạng, không đọc/ghi cache (dữ liệu nhạy cảm, mutation).
  networkOnly,

  /// Có cache còn hạn (trong `maxStale`) thì dùng luôn, không gọi mạng.
  /// Hết hạn hoặc chưa có thì gọi mạng rồi lưu lại.
  cacheFirst,

  /// Gọi mạng trước (gửi kèm ETag/Last-Modified để server trả 304). Lỗi mạng
  /// hoặc 5xx thì trả về bản cache (nếu còn trong `maxStale`).
  networkFirst,

  /// Trả bản cache ngay (nếu có), đồng thời gọi mạng để làm mới và phát bản
  /// mới sau. Chỉ dùng được qua `ApiClient.getStaleWhileRevalidate`, vì một
  /// request HTTP chỉ có một response.
  staleWhileRevalidate,

  /// Tôn trọng header Cache-Control của server (mặc định của RFC 7234).
  standard,
}

/// Cấu hình cache dùng chung.
abstract final class HttpCacheConfig {
  /// Tăng số này khi format response cache không còn tương thích (đổi cách
  /// serialize, đổi API version...). Entry của version cũ bị xoá lúc khởi động.
  static const schemaVersion = 1;

  /// Mặc định giữ cache tối đa 7 ngày cho các policy có dùng cache.
  static const defaultMaxStale = Duration(days: 7);

  /// Status code cho phép fallback sang cache khi dùng
  /// [AppCachePolicy.networkFirst].
  static const fallbackStatusCodes = [500, 502, 503, 504];
}

/// Chuyển [AppCachePolicy] thành [CacheOptions] của dio_cache_interceptor.
CacheOptions cacheOptionsFor(
  AppCachePolicy policy,
  CacheOptions base, {
  Duration? maxStale,
}) {
  final stale = maxStale ?? HttpCacheConfig.defaultMaxStale;
  return switch (policy) {
    AppCachePolicy.networkOnly => base.copyWith(policy: CachePolicy.noCache),
    AppCachePolicy.cacheFirst => base.copyWith(
      policy: CachePolicy.forceCache,
      maxStale: stale,
    ),
    AppCachePolicy.networkFirst ||
    AppCachePolicy.staleWhileRevalidate => base.copyWith(
      policy: CachePolicy.refreshForceCache,
      maxStale: stale,
      hitCacheOnNetworkFailure: true,
      hitCacheOnErrorCodes: HttpCacheConfig.fallbackStatusCodes,
    ),
    AppCachePolicy.standard => base.copyWith(
      policy: CachePolicy.request,
      maxStale: stale,
    ),
  };
}

/// Tạo [Options] với policy cache, ví dụ:
/// `dio.get('/products', options: cachePolicyOptions(...))`.
Options cachePolicyOptions(
  AppCachePolicy policy,
  CacheOptions base, {
  Duration? maxStale,
  Options? options,
}) {
  final extra = cacheOptionsFor(policy, base, maxStale: maxStale).toExtra();
  return (options ?? Options()).copyWith(extra: {...?options?.extra, ...extra});
}

/// `true` nếu response lấy từ cache thay vì từ mạng.
bool isFromCache(Response<dynamic> response) =>
    response.extra[extraFromNetworkKey] == false;
