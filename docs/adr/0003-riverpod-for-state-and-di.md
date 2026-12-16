# ADR-0003: Riverpod 3 (codegen) cho state management và DI

- Trạng thái: Accepted
- Ngày: 2026-12-16

## Bối cảnh
Cần một cơ chế vừa quản lý state vừa inject dependency, dễ override khi test,
không phụ thuộc `BuildContext`.

## Quyết định
- Dùng `flutter_riverpod` 3 + `riverpod_annotation` + `riverpod_generator`.
  Viết provider bằng `@riverpod` / `@Riverpod(keepAlive: true)`, không viết tay.
- DI: dependency hạ tầng (ApiClient, Database, Repository...) là provider `keepAlive`.
  Cấu hình theo flavor đi qua `flavorConfigProvider`, được override trong `bootstrap()`.
- Không dùng get_it: một cơ chế DI duy nhất, override được theo từng test qua `ProviderContainer`.
- `ProviderContainer` được tạo trước `runApp` (`UncontrolledProviderScope`) để bootstrap
  có thể đọc provider khi khởi tạo dịch vụ.

## Hệ quả
- Phải chạy `build_runner` sau khi sửa provider.
- Domain layer không phụ thuộc Riverpod. Provider chỉ nằm ở data/presentation và core.
