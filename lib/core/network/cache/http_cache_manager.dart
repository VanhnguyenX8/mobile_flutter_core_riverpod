import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:mobile_flutter_core/core/database/daos/http_cache_dao.dart';
import 'package:mobile_flutter_core/core/network/cache/http_cache_key.dart';

/// API invalidation cho L2 HTTP cache.
class HttpCacheManager {
  new(this._store, this._dao, {required this.baseUrl});

  final CacheStore _store;
  final HttpCacheDao _dao;
  final String baseUrl;

  /// Xoá cache của đúng một request GET. [path] giống path truyền cho Dio.
  Future<void> invalidate(String path, {Map<String, dynamic>? query}) {
    return _store.delete(HttpCacheKey.build(url: resolve(path, query: query)));
  }

  /// Xoá mọi entry có path bắt đầu bằng [pathPrefix], bất kể query.
  /// Ví dụ `invalidatePrefix('/products')` xoá `/products`, `/products/1`,
  /// `/products?page=2` nhưng không xoá `/products-featured`.
  Future<void> invalidatePrefix(String pathPrefix) {
    final prefix = RegExp.escape(resolve(pathPrefix).toString());
    return _store.deleteFromPath(RegExp('^$prefix(?:[/?]|\$)'));
  }

  /// Xoá toàn bộ HTTP cache (gọi khi logout).
  Future<void> clearAll() => _dao.clear();

  /// Xoá entry của các schema version cũ. Gọi một lần lúc khởi động.
  Future<int> purgeOutdatedVersions() =>
      _dao.deleteWhereKeyNotStartsWith(HttpCacheKey.versionPrefix);

  /// Build URL đúng như Dio build cho request, để key khớp với key mà
  /// interceptor đã lưu.
  Uri resolve(String path, {Map<String, dynamic>? query}) {
    return RequestOptions(
      baseUrl: baseUrl,
      path: path,
      queryParameters: query,
    ).uri;
  }
}
