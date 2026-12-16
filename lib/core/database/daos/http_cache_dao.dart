import 'package:drift/drift.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';
import 'package:mobile_flutter_core/core/database/tables/http_cache_table.dart';

part 'http_cache_dao.g.dart';

@DriftAccessor(tables: [HttpCacheEntries])
class HttpCacheDao extends DatabaseAccessor<AppDatabase>
    with _$HttpCacheDaoMixin {
  new(super.attachedDatabase);

  Future<HttpCacheEntry?> find(String key) {
    return (select(
      httpCacheEntries,
    )..where((t) => t.cacheKey.equals(key))).getSingleOrNull();
  }

  Future<bool> exists(String key) async {
    final count = countAll(filter: httpCacheEntries.cacheKey.equals(key));
    final query = selectOnly(httpCacheEntries)..addColumns([count]);
    final row = await query.getSingle();
    return (row.read(count) ?? 0) > 0;
  }

  Future<List<HttpCacheEntry>> all() => select(httpCacheEntries).get();

  Future<void> upsert(HttpCacheEntriesCompanion entry) =>
      into(httpCacheEntries).insertOnConflictUpdate(entry);

  Future<int> deleteByKey(String key) {
    return (delete(
      httpCacheEntries,
    )..where((t) => t.cacheKey.equals(key))).go();
  }

  Future<int> deleteByKeys(Iterable<String> keys) {
    return (delete(httpCacheEntries)..where((t) => t.cacheKey.isIn(keys))).go();
  }

  /// Xoá các entry có cache key **không** bắt đầu bằng [prefix]. Dùng để
  /// dọn cache của schema version cũ.
  Future<int> deleteWhereKeyNotStartsWith(String prefix) {
    return (delete(httpCacheEntries)..where(
          (t) => t.cacheKey
              .like('${_escapeLike(prefix)}%', escapeChar: r'\')
              .not(),
        ))
        .go();
  }

  /// Xoá các entry có `priority <= maxPriority`, hoặc chỉ những entry đã quá
  /// `maxStale` nếu [staleOnly].
  Future<int> clean({
    required int maxPriority,
    required bool staleOnly,
    required DateTime now,
  }) {
    return (delete(httpCacheEntries)..where((t) {
          final byPriority = t.priority.isSmallerOrEqualValue(maxPriority);
          if (!staleOnly) return byPriority;
          return byPriority & t.maxStale.isSmallerThanValue(now);
        }))
        .go();
  }

  Future<int> clear() => delete(httpCacheEntries).go();

  static String _escapeLike(String value) => value
      .replaceAll(r'\', r'\\')
      .replaceAll('%', r'\%')
      .replaceAll('_', r'\_');
}
