---
paths:
  - "lib/core/database/**"
  - "test/drift/**"
---

# Database (Drift)

- Bảng mới ở `lib/core/database/tables/`, DAO ở `daos/`, khai báo trong `@DriftDatabase` của
  `app_database.dart`, thêm provider cho DAO.
- Đổi schema: tăng `schemaVersion`, chạy `dart run drift_dev make-migrations`, viết bước
  `fromXToY` trong `stepByStep(...)`, rồi chạy test migration sinh ra ở `test/drift/`.
- Không sửa migration đã phát hành; luôn thêm bước mới.
- Bảng chứa dữ liệu của user phải được xoá trong `clearAllData()` (logout).
- Chi tiết: `docs/database.md`.
