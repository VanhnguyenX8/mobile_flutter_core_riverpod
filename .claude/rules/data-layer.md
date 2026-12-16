---
paths:
  - "lib/features/*/data/**"
---

# Data layer

- `datasources/`: Retrofit API (`@RestApi()`, unnamed factory `factory(Dio dio) = _XApi;`) và
  local data source. Không chứa logic nghiệp vụ.
- `dtos/`: `json_serializable`/freezed khớp đúng JSON của server. `mappers/`: extension trên DTO/row/entity
  (`toEntity()`, `toCompanion()`, `toRequest()`); entity không biết DTO.
- `repositories/`: implementation + provider `@riverpod` ngay trong file (API và repository), kiểu
  trả về là **interface** của domain.
- Mọi lời gọi network/DB bọc trong `guard(() => ...)` để thành `Result`; trong hàm `async` viết
  `return await guard(...)` (lint `async_return_with_no_await`).
- Cache: truyền `cacheOptionsFor(AppCachePolicy.x, cacheOptions).toExtra()` qua `@Extras()`.
  Dữ liệu đã lưu trong Drift (offline-first qua `OfflineFirstSync`) thì dùng `networkOnly`.
- Endpoint không cần token: `@Extra({skipAuthExtraKey: true})`.
- Test repository bằng `FakeHttpAdapter` (`test/helpers/fake_http_adapter.dart`) và
  `NativeDatabase.memory()`; xem `test/features/products/product_repository_impl_test.dart`.
