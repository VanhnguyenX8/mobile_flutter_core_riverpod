import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:drift/drift.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';
import 'package:mobile_flutter_core/core/database/daos/http_cache_dao.dart';

/// [CacheStore] của dio_cache_interceptor, lưu vào bảng `http_cache_entries`
/// của [AppDatabase]. Nhờ vậy HTTP cache nằm chung DB với dữ liệu offline,
/// và `AppDatabase.clearAllData()` xoá luôn cache khi logout.
class DriftCacheStore extends CacheStore {
  new(this._dao, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final HttpCacheDao _dao;
  final DateTime Function() _clock;

  @override
  Future<bool> exists(String key) => _dao.exists(key);

  @override
  Future<CacheResponse?> get(String key) async {
    final entry = await _dao.find(key);
    return entry == null ? null : _toResponse(entry);
  }

  @override
  Future<List<CacheResponse>> getFromPath(
    RegExp pathPattern, {
    Map<String, String?>? queryParams,
  }) async {
    final entries = await _dao.all();
    return [
      for (final e in entries)
        if (pathExists(e.url, pathPattern, queryParams: queryParams))
          _toResponse(e),
    ];
  }

  @override
  Future<void> set(CacheResponse response) {
    return _dao.upsert(
      HttpCacheEntriesCompanion.insert(
        cacheKey: response.key,
        url: response.url,
        statusCode: response.statusCode,
        content: Value(_bytes(response.content)),
        headers: Value(_bytes(response.headers)),
        cacheControl: response.cacheControl.toHeader(),
        date: Value(response.date),
        eTag: Value(response.eTag),
        expires: Value(response.expires),
        lastModified: Value(response.lastModified),
        maxStale: Value(response.maxStale),
        priority: response.priority.index,
        requestDate: response.requestDate,
        responseDate: response.responseDate,
      ),
    );
  }

  @override
  Future<void> delete(String key, {bool staleOnly = false}) async {
    if (staleOnly) {
      final entry = await get(key);
      if (entry == null || !entry.isStaled()) return;
    }
    await _dao.deleteByKey(key);
  }

  @override
  Future<void> deleteFromPath(
    RegExp pathPattern, {
    Map<String, String?>? queryParams,
  }) async {
    final matches = await getFromPath(pathPattern, queryParams: queryParams);
    if (matches.isEmpty) return;
    await _dao.deleteByKeys(matches.map((r) => r.key));
  }

  @override
  Future<void> clean({
    CachePriority priorityOrBelow = CachePriority.high,
    bool staleOnly = false,
  }) async {
    await _dao.clean(
      maxPriority: priorityOrBelow.index,
      staleOnly: staleOnly,
      now: _clock(),
    );
  }

  /// DB do [AppDatabase] quản lý vòng đời, store không đóng nó.
  @override
  Future<void> close() async {}

  CacheResponse _toResponse(HttpCacheEntry e) {
    return CacheResponse(
      cacheControl: CacheControl.fromString(e.cacheControl),
      content: e.content,
      date: e.date,
      eTag: e.eTag,
      expires: e.expires,
      headers: e.headers,
      key: e.cacheKey,
      lastModified: e.lastModified,
      maxStale: e.maxStale,
      priority: CachePriority.values[e.priority],
      requestDate: e.requestDate,
      responseDate: e.responseDate,
      url: e.url,
      statusCode: e.statusCode,
    );
  }

  static Uint8List? _bytes(List<int>? data) =>
      data == null ? null : Uint8List.fromList(data);
}
