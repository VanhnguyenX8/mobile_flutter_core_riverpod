import 'package:drift/drift.dart';

/// L2 HTTP cache (dio_cache_interceptor) lưu trong Drift.
/// Mỗi dòng là một `CacheResponse` của http_cache_core.
@DataClassName('HttpCacheEntry')
class HttpCacheEntries extends Table {
  /// Cache key: `v<schema>|<METHOD> <url>` (xem `HttpCacheKey`).
  TextColumn get cacheKey => text()();
  TextColumn get url => text()();
  IntColumn get statusCode => integer()();
  BlobColumn get content => blob().nullable()();
  BlobColumn get headers => blob().nullable()();
  TextColumn get cacheControl => text()();
  DateTimeColumn get date => dateTime().nullable()();
  TextColumn get eTag => text().nullable()();
  DateTimeColumn get expires => dateTime().nullable()();
  TextColumn get lastModified => text().nullable()();
  DateTimeColumn get maxStale => dateTime().nullable()();
  IntColumn get priority => integer()();
  DateTimeColumn get requestDate => dateTime()();
  DateTimeColumn get responseDate => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {cacheKey};
}
