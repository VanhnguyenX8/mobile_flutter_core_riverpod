import 'package:drift/drift.dart';

/// Bản sao cục bộ của products (offline-first, single source of truth).
///
/// Bảng của feature đặt ở `core/database` vì Drift cần khai báo mọi bảng
/// trong `AppDatabase` (ADR-0011).
@DataClassName('ProductRow')
@TableIndex(name: 'products_list_position', columns: {#listPosition})
class Products extends Table {
  /// Id do server cấp.
  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get category => text()();
  RealColumn get price => real()();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  RealColumn get rating => real().nullable()();
  TextColumn get thumbnailUrl => text().nullable()();

  /// Vị trí trong danh sách của server ở lần sync gần nhất. `null` nghĩa là
  /// không thuộc trang nào đã sync (ví dụ vừa tạo, hoặc đã bị đẩy khỏi danh
  /// sách). Danh sách đọc từ DB theo cột này.
  IntColumn get listPosition => integer().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
