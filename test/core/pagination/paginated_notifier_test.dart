import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/core/pagination/paginated_notifier.dart';
import 'package:mobile_flutter_core/core/pagination/pagination.dart';

/// Nguồn dữ liệu giả: 45 phần tử, có thể bật lỗi.
class _Source {
  static const total = 45;
  Failure? failNext;

  Future<Result<PageResult<int, int>>> page(int offset, int size) async {
    final failure = failNext;
    if (failure != null) {
      failNext = null;
      return Err(failure);
    }
    final end = (offset + size).clamp(0, total);
    final items = [for (var i = offset; i < end; i++) i];
    return Success(
      PageResult.offset(items: items, offset: offset, pageSize: size),
    );
  }
}

final _source = _Source();

class _Numbers extends AsyncNotifier<PaginationState<int, int>>
    with PaginatedNotifier<int, int> {
  @override
  Future<PaginationState<int, int>> build() => loadFirstPage();

  @override
  int? get firstPageKey => 0;

  @override
  Future<Result<PageResult<int, int>>> fetchPage(int? key, int pageSize) =>
      _source.page(key!, pageSize);
}

final _numbersProvider =
    AsyncNotifierProvider<_Numbers, PaginationState<int, int>>(_Numbers.new);

void main() {
  late ProviderContainer container;

  setUp(() {
    _source.failNext = null;
    container = ProviderContainer(retry: (_, _) => null);
  });

  tearDown(() => container.dispose());

  Future<PaginationState<int, int>> first() =>
      container.read(_numbersProvider.future);

  PaginationState<int, int> current() =>
      container.read(_numbersProvider).requireValue;

  test('loads the first page', () async {
    final state = await first();

    expect(state.items, hasLength(20));
    expect(state.hasMore, isTrue);
    expect(state.nextKey, 20);
  });

  test('loadMore appends pages until the end', () async {
    await first();
    final notifier = container.read(_numbersProvider.notifier);

    await notifier.loadMore();
    await notifier.loadMore();

    expect(current().items, List.generate(45, (i) => i));
    expect(current().hasMore, isFalse);

    await notifier.loadMore();
    expect(current().items, hasLength(45));
  });

  test('loadMore failure keeps items and exposes loadMoreError', () async {
    await first();
    _source.failNext = const NetworkFailure();

    await container.read(_numbersProvider.notifier).loadMore();

    expect(current().items, hasLength(20));
    expect(current().loadMoreError, isA<NetworkFailure>());
    expect(current().isLoadingMore, isFalse);
  });

  test('refresh resets to the first page', () async {
    await first();
    final notifier = container.read(_numbersProvider.notifier);
    await notifier.loadMore();

    await notifier.refresh();

    expect(current().items, hasLength(20));
    expect(current().isRefreshing, isFalse);
  });

  test('refresh failure keeps old data and exposes refreshError', () async {
    await first();
    _source.failNext = const ServerFailure(statusCode: 500);

    await container.read(_numbersProvider.notifier).refresh();

    expect(current().items, hasLength(20));
    expect(current().refreshError, isA<ServerFailure>());
  });

  test('first page failure surfaces as AsyncError', () async {
    _source.failNext = const NetworkFailure();
    final sub = container.listen(_numbersProvider, (_, _) {});
    addTearDown(sub.close);

    await expectLater(first(), throwsA(isA<NetworkFailure>()));
    expect(container.read(_numbersProvider).hasError, isTrue);
  });
}
