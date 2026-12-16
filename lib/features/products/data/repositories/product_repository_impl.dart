import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';
import 'package:mobile_flutter_core/core/database/daos/products_dao.dart';
import 'package:mobile_flutter_core/core/error/app_exception.dart';
import 'package:mobile_flutter_core/core/error/failure_mapper.dart';
import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/core/network/api_client.dart';
import 'package:mobile_flutter_core/core/network/cache/cache_policy.dart';
import 'package:mobile_flutter_core/core/network/cache/offline_first_sync.dart';
import 'package:mobile_flutter_core/core/network/network_providers.dart';
import 'package:mobile_flutter_core/core/pagination/pagination.dart';
import 'package:mobile_flutter_core/features/products/data/datasources/product_api.dart';
import 'package:mobile_flutter_core/features/products/data/mappers/product_mapper.dart';
import 'package:mobile_flutter_core/features/products/domain/entities/product.dart';
import 'package:mobile_flutter_core/features/products/domain/repositories/product_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'product_repository_impl.g.dart';

/// Offline-first:
/// - Danh sách và chi tiết luôn đọc từ bảng `products` (Drift).
/// - Network chỉ đồng bộ vào DB qua [OfflineFirstSync], khi dữ liệu cũ hơn
///   `maxAge` hoặc khi user kéo để làm mới.
/// - HTTP cache không dùng cho products (DB đã là cache), nên các request
///   này dùng `networkOnly`. Danh mục (ít đổi) dùng `cacheFirst`.
class ProductRepositoryImpl implements ProductRepository {
  new({
    required this._api,
    required this._client,
    required this._dao,
    required this._sync,
    required CacheOptions cacheOptions,
    this._listMaxAge = const Duration(minutes: 5),
    this._itemMaxAge = const Duration(minutes: 5),
    DateTime Function()? clock,
  }) : _noCache = cacheOptionsFor(
         AppCachePolicy.networkOnly,
         cacheOptions,
       ).toExtra(),
       _clock = clock ?? DateTime.now;

  final ProductApi _api;
  final ApiClient _client;
  final ProductsDao _dao;
  final OfflineFirstSync _sync;
  final Duration _listMaxAge;
  final Duration _itemMaxAge;
  final Map<String, dynamic> _noCache;
  final DateTime Function() _clock;

  static const _listPrefix = 'products/list';
  static String _pageKey(int offset, int limit) =>
      '$_listPrefix?offset=$offset&limit=$limit';

  static String _itemKey(int id) => 'products/item/$id';

  @override
  Future<Result<PageResult<Product, int>>> getPage({
    required int offset,
    required int limit,
    bool forceRefresh = false,
  }) async {
    final key = _pageKey(offset, limit);
    if (forceRefresh && offset == 0) {
      // Làm mới từ đầu: các trang sau cũng phải tải lại khi cuộn tới.
      await _sync.invalidatePrefix(_listPrefix);
    }

    final synced = await _sync.syncIfStale(
      key,
      maxAge: _listMaxAge,
      force: forceRefresh,
      fetch: () async {
        final page = await _api.getProducts(
          limit,
          offset,
          ProductApi.listFields,
          _noCache,
        );
        final now = _clock();
        await _dao.replacePage(
          offset: offset,
          limit: limit,
          rows: [
            for (final (i, dto) in page.products.indexed)
              dto.toCompanion(updatedAt: now, position: offset + i),
          ],
        );
        // Lưu tổng số phần tử làm "cursor" để biết còn trang sau khi offline.
        return '${page.total}';
      },
    );

    return await guard(() async {
      final rows = await _dao.page(offset: offset, limit: limit);
      // Sync lỗi và DB không có gì để hiển thị: báo lỗi cho UI.
      if (synced case Err(:final failure) when rows.isEmpty) throw failure;
      return PageResult(
        items: [for (final row in rows) row.toEntity()],
        nextKey: await _nextOffset(key, offset + limit),
      );
    });
  }

  Future<int?> _nextOffset(String key, int next) async {
    final total = int.tryParse(await _sync.lastCursor(key) ?? '');
    if (total != null) return next < total ? next : null;
    return await _dao.hasPositionFrom(next) ? next : null;
  }

  @override
  Future<bool> isListStale({required int pageSize}) =>
      _sync.isStale(_pageKey(0, pageSize), maxAge: _listMaxAge);

  @override
  Stream<Product?> watchProduct(int id) =>
      _dao.watchById(id).map((row) => row?.toEntity());

  @override
  Future<Result<Product>> syncProduct(int id, {bool force = false}) async {
    final synced = await _sync.syncIfStale(
      _itemKey(id),
      maxAge: _itemMaxAge,
      force: force,
      fetch: () async {
        final dto = await _api.getProduct(id, _noCache);
        await _dao.upsert(dto.toCompanion(updatedAt: _clock()));
        return null;
      },
    );
    if (synced case Err(:final failure)) return Err(failure);
    return await guard(() async {
      final row = await _dao.findById(id);
      if (row == null) throw CacheException('Product $id not found locally');
      return row.toEntity();
    });
  }

  @override
  Future<Result<List<String>>> getCategories() => guard(() async {
    final res = await _client.get<List<dynamic>>(
      '/products/category-list',
      policy: AppCachePolicy.cacheFirst,
      maxStale: const Duration(days: 1),
    );
    return [...?res.data?.whereType<String>()];
  });

  @override
  Future<Result<Product>> create(ProductDraft draft) => guard(() async {
    final dto = await _api.create(draft.toRequest());
    await _dao.upsert(dto.toCompanion(updatedAt: _clock()));
    return (await _dao.findById(dto.id))!.toEntity();
  });

  @override
  Future<Result<Product>> update(int id, ProductDraft draft) => guard(() async {
    final dto = await _api.update(id, draft.toRequest());
    await _dao.upsert(dto.toCompanion(updatedAt: _clock()));
    return (await _dao.findById(id))!.toEntity();
  });

  @override
  Future<Result<void>> delete(int id) => guard(() async {
    await _api.delete(id);
    await _dao.deleteById(id);
    await _sync.invalidate(_itemKey(id));
  });
}

@riverpod
ProductApi productApi(Ref ref) => ProductApi(ref.watch(dioProvider));

@riverpod
ProductRepository productRepository(Ref ref) => ProductRepositoryImpl(
  api: ref.watch(productApiProvider),
  client: ref.watch(apiClientProvider),
  dao: ref.watch(productsDaoProvider),
  sync: ref.watch(offlineFirstSyncProvider),
  cacheOptions: ref.watch(httpCacheOptionsProvider),
);
