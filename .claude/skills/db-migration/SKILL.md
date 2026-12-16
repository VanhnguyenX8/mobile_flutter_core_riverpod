---
name: db-migration
description: Thay đổi schema Drift an toàn (thêm bảng/cột/index), tăng schemaVersion, sinh snapshot và bước migration bằng make-migrations, viết test migration. Dùng khi cần lưu dữ liệu offline mới hoặc đổi cấu trúc bảng.
argument-hint: "<mô tả thay đổi>"
---

# Migration Drift: $ARGUMENTS

Đọc `docs/database.md` trước. Schema hiện tại: xem `schemaVersion` trong
`lib/core/database/app_database.dart`.

1. Sửa/thêm bảng trong `lib/core/database/tables/` (bảng mới: `@DataClassName('XRow')`), DAO trong
   `daos/`, khai báo trong `@DriftDatabase(tables: [...], daos: [...])`, thêm provider DAO.
2. Tăng `schemaVersion` lên N+1.
3. `dart run build_runner build`
4. `dart run drift_dev make-migrations` → sinh `drift_schemas/` snapshot vN+1, cập nhật
   `app_database.steps.dart` và test trong `test/drift/`.
5. Viết bước trong `stepByStep(...)` của `migration`:
   ```dart
   from3To4: (m, schema) async {
     await m.createTable(schema.orders);
     await m.addColumn(schema.products, schema.products.brand);
   },
   ```
   Không sửa các bước cũ đã phát hành.
6. Dữ liệu của user: thêm bảng vào `clearAllData()` (logout xoá sạch).
7. Thêm test dữ liệu giữ nguyên qua migration (mẫu `test/drift/app_database/migration_test.dart`).
8. Cập nhật lịch sử schema trong `docs/database.md`, rồi skill `verify`.
