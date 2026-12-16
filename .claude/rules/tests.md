---
paths:
  - "test/**"
---

# Test

- Cấu trúc thư mục test phản chiếu `lib/` (`lib/core/x/y.dart` → `test/core/x/y_test.dart`).
- Fakes dùng chung ở `test/helpers/fakes.dart` (`MemorySecureStorage`, `MemoryKeyValueStore`,
  `FakeNotificationService`) và `test/helpers/fake_http_adapter.dart` (`FakeHttpAdapter`,
  `jsonBody`, `offline`). Viết fake tay, không thêm mockito/mocktail.
- `ProviderContainer`/`ProviderScope` luôn có `retry: (_, _) => null` và
  `addTearDown(container.dispose)`.
- DB: `AppDatabase(NativeDatabase.memory())`, đóng trong `tearDown`.
- Widget test của cả app phải override `flavorConfigProvider`, repository bằng fake,
  `keyValueStoreProvider` bằng `MemoryKeyValueStore`, `notificationServiceProvider` bằng
  `FakeNotificationService` (xem `test/app/app_test.dart`).
- Hàm thuần (redirect, mapping, parse version) ưu tiên unit test thay vì widget test.
- Test kiểm tra hành vi quan sát được (Result, state, request đã gửi), không kiểm tra chi tiết
  private.
