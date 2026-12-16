// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'http_cache_dao.dart';

// ignore_for_file: type=lint
mixin _$HttpCacheDaoMixin on DatabaseAccessor<AppDatabase> {
  $HttpCacheEntriesTable get httpCacheEntries =>
      attachedDatabase.httpCacheEntries;
  HttpCacheDaoManager get managers => HttpCacheDaoManager(this);
}

class HttpCacheDaoManager {
  final _$HttpCacheDaoMixin _db;
  HttpCacheDaoManager(this._db);
  $$HttpCacheEntriesTableTableManager get httpCacheEntries =>
      $$HttpCacheEntriesTableTableManager(
        _db.attachedDatabase,
        _db.httpCacheEntries,
      );
}
