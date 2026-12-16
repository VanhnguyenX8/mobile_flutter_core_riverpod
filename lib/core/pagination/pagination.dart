import 'package:meta/meta.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';

/// Một trang dữ liệu. [nextKey] == `null` nghĩa là đã hết dữ liệu.
///
/// Dart thuần, nên domain dùng được. `K` là kiểu khoá trang:
/// - Offset pagination: `K = int` (offset của phần tử kế tiếp).
/// - Cursor pagination: `K = String` (cursor backend trả về).
@immutable
class PageResult<T, K> {
  const new({required this.items, required this.nextKey});

  /// Offset: còn trang sau khi trang này đầy đủ [pageSize] phần tử.
  factory offset({
    required List<T> items,
    required int offset,
    required int pageSize,
  }) {
    final next = items.length < pageSize ? null : offset + items.length;
    return PageResult(items: items, nextKey: next as K?);
  }

  /// Cursor: backend trả `nextCursor` (null/rỗng khi hết).
  factory cursor({required List<T> items, required String? nextCursor}) {
    final next = (nextCursor == null || nextCursor.isEmpty) ? null : nextCursor;
    return PageResult(items: items, nextKey: next as K?);
  }

  final List<T> items;
  final K? nextKey;

  bool get isLast => nextKey == null;
}

/// State của một danh sách phân trang.
@immutable
class PaginationState<T, K> {
  const new({
    this.items = const [],
    this.nextKey,
    this.hasMore = true,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.loadMoreError,
    this.refreshError,
  });

  final List<T> items;
  final K? nextKey;
  final bool hasMore;
  final bool isLoadingMore;
  final bool isRefreshing;

  /// Lỗi khi tải trang tiếp theo (hiện nút thử lại ở cuối danh sách).
  final Failure? loadMoreError;

  /// Lỗi khi pull-to-refresh (giữ dữ liệu cũ, báo lỗi bằng snackbar).
  final Failure? refreshError;

  bool get isEmpty => items.isEmpty && !hasMore;

  PaginationState<T, K> copyWith({
    List<T>? items,
    K? Function()? nextKey,
    bool? hasMore,
    bool? isLoadingMore,
    bool? isRefreshing,
    Failure? Function()? loadMoreError,
    Failure? Function()? refreshError,
  }) {
    return PaginationState(
      items: items ?? this.items,
      nextKey: nextKey != null ? nextKey() : this.nextKey,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      loadMoreError: loadMoreError != null
          ? loadMoreError()
          : this.loadMoreError,
      refreshError: refreshError != null ? refreshError() : this.refreshError,
    );
  }
}
