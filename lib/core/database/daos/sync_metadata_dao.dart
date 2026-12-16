import 'package:drift/drift.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';
import 'package:mobile_flutter_core/core/database/tables/sync_metadata_table.dart';

part 'sync_metadata_dao.g.dart';

@DriftAccessor(tables: [SyncMetadata])
class SyncMetadataDao extends DatabaseAccessor<AppDatabase>
    with _$SyncMetadataDaoMixin {
  new(super.attachedDatabase);

  Future<SyncMetadataEntry?> find(String resourceKey) {
    return (select(
      syncMetadata,
    )..where((t) => t.resourceKey.equals(resourceKey))).getSingleOrNull();
  }

  Future<void> markSynced(
    String resourceKey, {
    required DateTime syncedAt,
    String? cursor,
  }) {
    return into(syncMetadata).insertOnConflictUpdate(
      SyncMetadataCompanion.insert(
        resourceKey: resourceKey,
        lastSyncedAt: syncedAt,
        cursor: Value(cursor),
      ),
    );
  }

  /// `true` nếu chưa sync bao giờ hoặc lần sync cuối đã quá [maxAge].
  Future<bool> isStale(
    String resourceKey, {
    required Duration maxAge,
    required DateTime now,
  }) async {
    final entry = await find(resourceKey);
    if (entry == null) return true;
    return now.difference(entry.lastSyncedAt) > maxAge;
  }

  Future<int> remove(String resourceKey) {
    return (delete(
      syncMetadata,
    )..where((t) => t.resourceKey.equals(resourceKey))).go();
  }

  /// Xoá mọi key bắt đầu bằng [prefix] (ví dụ `products:`).
  Future<int> removeByPrefix(String prefix) {
    final escaped = prefix
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    return (delete(
      syncMetadata,
    )..where((t) => t.resourceKey.like('$escaped%', escapeChar: r'\'))).go();
  }
}
