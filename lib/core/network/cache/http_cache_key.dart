import 'package:mobile_flutter_core/core/network/cache/cache_policy.dart';

/// Cache key đọc được: `v1|GET https://api/x?a=1&b=2`.
///
/// Query được sắp theo thứ tự key, nên `?b=2&a=1` và `?a=1&b=2` dùng chung
/// một entry. Có prefix version để huỷ toàn bộ cache khi đổi schema
/// (xem [HttpCacheConfig.schemaVersion]).
abstract final class HttpCacheKey {
  static String get versionPrefix => 'v${HttpCacheConfig.schemaVersion}|';

  /// Dùng làm `CacheOptions.keyBuilder`.
  static String build({
    required Uri url,
    Map<String, String>? headers,
    Object? body,
  }) => '${versionPrefix}GET ${normalize(url)}';

  static String normalize(Uri url) {
    final params = url.queryParametersAll;
    if (params.isEmpty) {
      return Uri(
        scheme: url.scheme,
        userInfo: url.userInfo,
        host: url.host,
        port: url.hasPort ? url.port : null,
        path: url.path,
      ).toString();
    }
    final keys = params.keys.toList()..sort();
    return url
        .replace(
          queryParameters: {
            for (final k in keys) k: [...params[k]!]..sort(),
          },
        )
        .toString();
  }
}
