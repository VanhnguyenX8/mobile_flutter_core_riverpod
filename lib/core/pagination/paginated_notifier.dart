import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/core/pagination/pagination.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

/// Logic phân trang dùng chung cho AsyncNotifier sinh bởi riverpod_generator.
///
/// - Trang đầu tải trong `build()`, nên loading/error của trang đầu đi qua
///   `AsyncValue` (hiện LoadingView/ErrorView).
/// - [loadMore] và [refresh] cập nhật `state.value` mà không xoá dữ liệu cũ.
///
/// ```dart
/// @riverpod
/// class ProductList extends _$ProductList
///     with PaginatedNotifier<Product, int> {
///   @override
///   Future<PaginationState<Product, int>> build() => loadFirstPage();
///
///   @override
///   int? get firstPageKey => 0;
///
///   @override
///   Future<Result<PageResult<Product, int>>> fetchPage(
///     int? key,
///     int size,
///   ) => ref.read(productRepositoryProvider).getPage(key!, size);
/// }
/// ```
mixin PaginatedNotifier<T, K>
    on AnyNotifier<AsyncValue<PaginationState<T, K>>, PaginationState<T, K>> {
  /// Số phần tử mỗi trang.
  int get pageSize => 20;

  /// Khoá của trang đầu: `0` cho offset, `null` cho cursor.
  K? get firstPageKey;

  Future<Result<PageResult<T, K>>> fetchPage(K? key, int pageSize);

  /// Gọi trong `build()`. Lỗi trang đầu được ném ra để `AsyncValue` thành
  /// `AsyncError`.
  Future<PaginationState<T, K>> loadFirstPage() async {
    final result = await fetchPage(firstPageKey, pageSize);
    return switch (result) {
      Success(:final value) => PaginationState(
        items: value.items,
        nextKey: value.nextKey,
        hasMore: !value.isLast,
      ),
      Err(:final failure) => throw failure,
    };
  }

  /// Tải trang tiếp theo. Bỏ qua nếu đang tải, đã hết, hoặc trang đầu chưa
  /// xong.
  Future<void> loadMore() async {
    final current = state.value;
    if (current == null ||
        state.isLoading ||
        current.isLoadingMore ||
        current.isRefreshing ||
        !current.hasMore) {
      return;
    }

    state = AsyncData(
      current.copyWith(isLoadingMore: true, loadMoreError: () => null),
    );
    final result = await fetchPage(current.nextKey, pageSize);
    final latest = state.value ?? current;
    // Danh sách đã bị refresh trong lúc tải: bỏ kết quả cũ.
    if (!latest.isLoadingMore) return;

    state = AsyncData(switch (result) {
      Success(:final value) => latest.copyWith(
        items: [...latest.items, ...value.items],
        nextKey: () => value.nextKey,
        hasMore: !value.isLast,
        isLoadingMore: false,
      ),
      Err(:final failure) => latest.copyWith(
        isLoadingMore: false,
        loadMoreError: () => failure,
      ),
    });
  }

  /// Pull-to-refresh: tải lại trang đầu, giữ dữ liệu cũ cho tới khi xong.
  Future<void> refresh() async {
    final current = state.value;
    if (current == null) {
      // Trang đầu đang lỗi/đang tải: chạy lại build().
      ref.invalidateSelf();
      return;
    }

    state = AsyncData(
      current.copyWith(
        isRefreshing: true,
        isLoadingMore: false,
        refreshError: () => null,
      ),
    );
    final result = await fetchPage(firstPageKey, pageSize);
    final latest = state.value ?? current;

    state = AsyncData(switch (result) {
      Success(:final value) => PaginationState(
        items: value.items,
        nextKey: value.nextKey,
        hasMore: !value.isLast,
      ),
      Err(:final failure) => latest.copyWith(
        isRefreshing: false,
        refreshError: () => failure,
      ),
    });
  }
}
