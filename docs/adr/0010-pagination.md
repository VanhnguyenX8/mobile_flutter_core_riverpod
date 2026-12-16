# ADR-0010: Pagination bằng mixin trên AsyncNotifier

- Trạng thái: Accepted
- Ngày: 2026-12-16

## Bối cảnh
Nhiều màn hình là danh sách phân trang. API có thể dùng offset/page hoặc cursor. Cần
pull-to-refresh, infinite scroll, và xử lý lỗi mà không làm mất dữ liệu đang hiển thị.

## Quyết định
- `PageResult<T, K>` và `PaginationState<T, K>` là generic theo kiểu key trang `K`
  (`int` cho offset/page, `String` cho cursor). `PageResult.offset(...)` / `.cursor(...)` tự
  tính `nextKey`.
- `mixin PaginatedNotifier<T, K>` áp lên notifier sinh bởi `@riverpod` (dùng `AnyNotifier`,
  vì `$AsyncNotifier` là API nội bộ của Riverpod 3). Feature chỉ cần khai báo `firstPageKey`
  và `fetchPage`, rồi gọi `loadFirstPage()` trong `build()`.
- Trang đầu lỗi trả về `AsyncError` (UI hiện `ErrorView`). Lỗi khi `loadMore` hoặc `refresh`
  được giữ trong `loadMoreError` / `refreshError`, và dữ liệu cũ vẫn được giữ.
- `loadMore` bỏ qua lệnh gọi khi đang tải hoặc đã hết trang (chống gọi trùng khi cuộn).
- `PaginatedListView` (shared widget) gồm `RefreshIndicator`, infinite scroll theo ngưỡng
  khoảng cách tới cuối danh sách, footer spinner/retry, và snackbar khi refresh lỗi.

## Hệ quả
- Một notifier phân trang chỉ khoảng 15 dòng. Logic phân trang được test một lần
  (`paginated_notifier_test.dart`).
- Riverpod 3 tự retry provider bị lỗi. Test dùng `ProviderContainer(retry: (_, _) => null)`
  để thấy `AsyncError` ngay.
