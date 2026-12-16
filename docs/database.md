# Local database (Drift)

- File: `lib/core/database/app_database.dart`
- Bảng: `lib/core/database/tables/`. DAO: `lib/core/database/daos/`. Bảng của feature (ví dụ`n  `products`) cũng đặt ở đây, vì `AppDatabase` (core) phải khai báo mọi bảng. Nếu đặt bảng`n  trong `features/` thì core sẽ phải import feature (ADR-0011).`n- Repository của feature dùng DAO qua provider (ví dụ `productsDaoProvider`).`n`n## Lịch sử schema`n| Version | Thay đổi |`n|---|---|`n| 1 | `sync_metadata` |`n| 2 | `http_cache_entries` (HTTP cache, Phase 3) |`n| 3 | `products` + index `products_list_position` (Phase 6) |

## Thêm hoặc sửa bảng
1. Sửa/thêm class `Table`, đăng ký vào `@DriftDatabase`.
2. Tăng `schemaVersion` trong `AppDatabase`.
3. Thêm migration vào `MigrationStrategy`, theo kiểu step-by-step:

   ```dart
   onUpgrade: stepByStep(
     from1To2: (m, schema) async {
       await m.addColumn(schema.products, schema.products.updatedAt);
     },
   ),
   ```

4. Sinh code, snapshot schema và test migration:

   ```bash
   dart run build_runner build
   dart run drift_dev make-migrations
   ```

   Lệnh này lưu schema vào `drift_schemas/`, sinh `stepByStep` vào `*.steps.dart` và sinh
   test migration vào `test/drift/` (đã cấu hình trong `build.yaml`). Hãy commit `drift_schemas/`.

## Xoá dữ liệu khi logout
`AppDatabase.clearAllData()` xoá dữ liệu mọi bảng trong một transaction.

## Debug
Trên Android, DB nằm ở `/data/data/<appId>/app_flutter/app_db.sqlite`. Mở bằng
*App Inspection → Database Inspector* của Android Studio.
