# ADR-0007: Phân tầng lưu trữ cục bộ

- Trạng thái: Accepted
- Ngày: 2026-12-16

## Quyết định
| Dữ liệu | Nơi lưu | Interface |
|---|---|---|
| Token, secret | `flutter_secure_storage` (Keychain / Android Keystore) | `SecureStorage` |
| Cài đặt, cờ nhỏ | `SharedPreferencesAsync` | `KeyValueStore` |
| Dữ liệu nghiệp vụ offline-first | Drift (SQLite) | DAO trong `core/database` hoặc trong từng feature |

- Dùng `SharedPreferencesAsync` thay cho `SharedPreferences` (bản cũ có cache đồng bộ):
  bản async không có cache nên không bị lệch dữ liệu khi background isolate (FCM) cùng ghi.
  Giá trị cần có ngay ở frame đầu (theme, locale) được đọc sẵn trong `bootstrap()`.
- Keychain iOS dùng `first_unlock_this_device`: background task đọc được token sau khi
  máy mở khoá lần đầu, và token không đi theo bản backup sang máy khác.
- Drift:
  - `AppDatabase` mở bằng `drift_flutter` (`shareAcrossIsolates: true`, cho background isolate).
  - DateTime lưu dạng text ISO-8601 (`build.yaml`).
  - `clearAllData()` xoá dữ liệu mọi bảng khi logout nhưng giữ schema.
  - Bảng `sync_metadata` ghi thời điểm sync gần nhất và cursor của từng tài nguyên.
    Repository offline-first dùng bảng này để biết khi nào cần sync lại.
- Tất cả implementation đều bọc lỗi nền tảng thành `CacheException`.

## Hệ quả
- Bước bootstrap mở DB trước `runApp`, nên migration chạy xong trước khi có UI.
- Mỗi lần đổi schema phải tăng `schemaVersion` và viết migration (xem docs/database.md).
