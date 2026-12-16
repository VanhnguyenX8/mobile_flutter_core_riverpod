---
name: new-feature
description: Tạo feature mới đủ 3 layer (domain, data, presentation) theo Clean Architecture của repo, kèm route, chuỗi l10n và test. Dùng khi user muốn thêm màn hình/chức năng mới như "thêm feature orders", "tạo module profile".
argument-hint: "<tên_feature> [mô tả API]"
---

# Tạo feature mới: $ARGUMENTS

Mẫu tham chiếu đầy đủ: `lib/features/products/` (CRUD, offline-first, phân trang) và
`lib/features/auth/`. Đọc các file tương ứng trước khi viết, rồi làm theo thứ tự dưới đây.

## 0. Làm rõ (hỏi user nếu thiếu)
- Endpoint và JSON mẫu của backend (gọi thử nếu là API công khai để xác nhận contract).
- Cần offline (lưu Drift) hay chỉ HTTP cache? Có phân trang không?

## 1. Domain — `lib/features/<f>/domain/`
- `entities/<x>.dart`: freezed, không JSON.
  ```dart
  @freezed
  abstract class Order with _$Order {
    const factory({required int id, required String code}) = _Order;
  }
  ```
- `repositories/<x>_repository.dart`: `abstract interface class`, trả `Future<Result<T>>`.

## 2. Data — `lib/features/<f>/data/`
- `dtos/`: `@JsonSerializable(createToJson: false)` cho response, `const new(...)`,
  `factory fromJson(Map<String, dynamic> json) => _$XFromJson(json);`.
- `datasources/<x>_api.dart`: `@RestApi() abstract class XApi { factory(Dio dio) = _XApi; ... }`,
  mỗi GET có `@Extras() Map<String, dynamic> extras` để chọn cache policy.
- `mappers/`: extension `toEntity()`.
- `repositories/<x>_repository_impl.dart`: bọc bằng `guard`, kèm provider:
  ```dart
  @riverpod
  XApi xApi(Ref ref) => XApi(ref.watch(dioProvider));

  @riverpod
  XRepository xRepository(Ref ref) => XRepositoryImpl(api: ref.watch(xApiProvider), ...);
  ```
- Offline: thêm bảng/DAO theo skill `db-migration`, đồng bộ qua `OfflineFirstSync`.

## 3. Presentation — `lib/features/<f>/presentation/`
- `<x>_providers.dart`: notifier `@riverpod` (phân trang: `PaginatedNotifier`).
- `<x>_page.dart`: `ConsumerWidget`, nhận callback điều hướng (`onOpen`, `onBack`...), **không**
  import routes. Dùng `LoadingView`/`ErrorView`/`EmptyView`, `context.l10n`, design tokens.

## 4. Nối vào app
- Route typed trong `lib/app/router/routes.dart` (thường là con của `HomeRoute`), truyền callback.
- Chuỗi: skill `add-translation` (en + vi).
- Nếu có deep link từ notification: skill `add-notification-type`.

## 5. Test — `test/features/<f>/`
- Repository: `FakeHttpAdapter` + `NativeDatabase.memory()` (mẫu
  `test/features/products/product_repository_impl_test.dart`): thành công, lỗi server, offline.
- Hàm thuần/notifier quan trọng.

## 6. Hoàn tất
- Chạy skill `verify`.
- Nếu feature đưa ra quyết định kiến trúc mới, viết ADR tiếp theo trong `docs/adr/`.
- Báo cáo: file đã tạo, endpoint giả định, việc user cần làm.
