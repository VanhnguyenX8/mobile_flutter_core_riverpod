import 'dart:async';

import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/core/network/cache/memory_cache.dart';
import 'package:mobile_flutter_core/core/pagination/paginated_notifier.dart';
import 'package:mobile_flutter_core/core/pagination/pagination.dart';
import 'package:mobile_flutter_core/features/products/data/repositories/product_repository_impl.dart';
import 'package:mobile_flutter_core/features/products/domain/entities/product.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'product_providers.g.dart';

/// Danh sách products có phân trang (offset).
@riverpod
class ProductList extends _$ProductList with PaginatedNotifier<Product, int> {
  /// Lần tải trang đầu tiếp theo có bỏ qua `maxAge` không (pull-to-refresh).
  bool _forceNext = false;

  @override
  Future<PaginationState<Product, int>> build() => loadFirstPage();

  @override
  int? get firstPageKey => 0;

  @override
  Future<Result<PageResult<Product, int>>> fetchPage(int? key, int pageSize) {
    final force = _forceNext;
    _forceNext = false;
    return ref
        .read(productRepositoryProvider)
        .getPage(offset: key ?? 0, limit: pageSize, forceRefresh: force);
  }

  /// Pull-to-refresh: luôn tải lại từ server.
  Future<void> pullToRefresh() {
    _forceNext = true;
    return refresh();
  }

  /// Khi app quay lại foreground: chỉ tải lại nếu dữ liệu đã cũ.
  Future<void> refreshIfStale() async {
    final stale = await ref
        .read(productRepositoryProvider)
        .isListStale(pageSize: pageSize);
    if (stale && ref.mounted) await refresh();
  }

  /// Cập nhật danh sách đang hiển thị sau khi tạo/sửa, không cần tải lại.
  /// Product mới được đưa lên đầu.
  void upsertLocal(Product product) {
    final current = state.value;
    if (current == null) return;
    final index = current.items.indexWhere((p) => p.id == product.id);
    final items = index < 0
        ? [product, ...current.items]
        : ([...current.items]..[index] = product);
    state = AsyncData(current.copyWith(items: items));
  }

  void removeLocal(int id) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(items: [...current.items.where((p) => p.id != id)]),
    );
  }
}

/// Chi tiết product, đọc từ DB (cập nhật ngay khi DB đổi) và đồng bộ từ
/// server khi dữ liệu đã cũ.
///
/// - DB có dữ liệu: hiện ngay, kể cả khi offline.
/// - DB chưa có: chờ sync. Sync lỗi thì phát lỗi.
@riverpod
Stream<Product> productDetail(Ref ref, int id) {
  final repository = ref.watch(productRepositoryProvider);
  final controller = StreamController<Product>();
  Product? latest;
  Failure? syncFailure;
  var synced = false;

  void fail(Failure failure) {
    if (latest == null && !controller.isClosed) controller.addError(failure);
  }

  final sub = repository
      .watchProduct(id)
      .listen(
        (product) {
          if (product != null) {
            latest = product;
            controller.add(product);
          } else if (synced) {
            // Không có trong DB dù đã sync. Nếu đã từng hiện (vừa bị xoá)
            // thì giữ bản cuối, màn hình sẽ tự đóng.
            fail(syncFailure ?? const ServerFailure(statusCode: 404));
          }
        },
        onError: (Object error, StackTrace stack) {
          if (!controller.isClosed) controller.addError(error, stack);
        },
      );

  unawaited(
    repository.syncProduct(id).then((result) {
      synced = true;
      if (result case Err(:final failure)) {
        syncFailure = failure;
        fail(failure);
      }
    }),
  );

  ref.onDispose(() {
    unawaited(sub.cancel());
    unawaited(controller.close());
  });
  return controller.stream;
}

/// Danh mục (ít đổi): HTTP cache `cacheFirst` + giữ trong bộ nhớ 10 phút.
@riverpod
Future<List<String>> productCategories(Ref ref) async {
  ref.cacheFor(const Duration(minutes: 10));
  final result = await ref.watch(productRepositoryProvider).getCategories();
  return switch (result) {
    Success(:final value) => value,
    Err(:final failure) => throw failure,
  };
}

/// Tạo / sửa / xoá product. `state` dùng để hiện loading trên nút.
@riverpod
class ProductMutation extends _$ProductMutation {
  @override
  FutureOr<void> build() {}

  /// [id] `null` thì tạo mới.
  Future<Result<Product>> save({required ProductDraft draft, int? id}) async {
    state = const AsyncLoading();
    final repository = ref.read(productRepositoryProvider);
    final result = id == null
        ? await repository.create(draft)
        : await repository.update(id, draft);
    if (!ref.mounted) return result;
    _settle(result);
    if (result case Success(:final value)
        when ref.read(productListProvider.exists)) {
      ref.read(productListProvider.notifier).upsertLocal(value);
    }
    return result;
  }

  Future<Result<void>> delete(int id) async {
    state = const AsyncLoading();
    final result = await ref.read(productRepositoryProvider).delete(id);
    if (!ref.mounted) return result;
    _settle(result);
    if (result is Success && ref.read(productListProvider.exists)) {
      ref.read(productListProvider.notifier).removeLocal(id);
    }
    return result;
  }

  void _settle(Result<Object?> result) {
    state = switch (result) {
      Success() => const AsyncData(null),
      Err(:final failure) => AsyncError(failure, StackTrace.current),
    };
  }
}
