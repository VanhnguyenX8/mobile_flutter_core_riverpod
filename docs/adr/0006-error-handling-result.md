# ADR-0006: Error handling bằng `Result<T>` và sealed `Failure`

- Trạng thái: Accepted
- Ngày: 2026-12-16

## Bối cảnh
Ném exception xuyên qua các layer khiến UI dễ quên bắt lỗi, và kiểu lỗi không
hiện trên chữ ký hàm. Dartz/fpdart kéo theo cả một hệ functional mà team không cần.

## Quyết định
- `core/error` là Dart thuần, gồm:
  - `AppException` (sealed): data source **ném** (`NetworkException`, `ServerException`,
    `UnauthorizedException`, `CacheException`).
  - `Failure` (sealed): repository **trả về** (`NetworkFailure`, `ServerFailure`,
    `UnauthorizedFailure`, `CacheFailure`, `UnknownFailure`).
  - `Result<T>` (sealed) gồm `Success<T>` và `Err<T>`, có `fold`, `map`, `flatMap`, `valueOrNull`.
- Biến thể lỗi đặt tên **`Err`**, không đặt `Error`: một class `Error` tự viết sẽ che
  `dart:core.Error` trong mọi file import nó (`on Error catch`, `is Error` lặng lẽ
  trỏ sai class). Đây là khác biệt có chủ đích so với đặc tả ban đầu (`Success/Error`).
- Repository bọc mọi lời gọi bằng `guard(() => ...)`. `mapExceptionToFailure` là nơi duy
  nhất chuyển lỗi sang `Failure`. Phase 3 thêm `ErrorInterceptor` để chuyển `DioException`
  thành `AppException` trước khi lỗi đến repository, nhờ vậy mapper không phụ thuộc Dio.
- UI không hiển thị `Failure.message` (thông điệp kỹ thuật). UI dùng
  `failure.localizedMessage(l10n)`.

## Hệ quả
- `switch` trên `Result`/`Failure` được compiler kiểm tra đủ nhánh. Thêm loại Failure mới
  thì mọi chỗ chưa xử lý sẽ báo lỗi compile.
- `guard` bắt cả `Error` (ví dụ `TypeError` khi parse JSON sai) và trả về `UnknownFailure`
  kèm stack trace, để lỗi này vẫn được log/report thay vì làm crash UI.
