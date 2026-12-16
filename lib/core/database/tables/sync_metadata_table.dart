import 'package:drift/drift.dart';

/// Ghi lại lần sync gần nhất của từng tài nguyên offline-first
/// (ví dụ `products`, `products:category=42`). Repository dùng bảng này để
/// quyết định khi nào cần sync lại và lưu cursor phân trang.
@DataClassName('SyncMetadataEntry')
class SyncMetadata extends Table {
  TextColumn get resourceKey => text()();
  DateTimeColumn get lastSyncedAt => dateTime()();
  TextColumn get cursor => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {resourceKey};
}
