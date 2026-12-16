import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/core/network/api_client.dart';
import 'package:mobile_flutter_core/core/network/cache/drift_cache_store.dart';
import 'package:mobile_flutter_core/core/network/cache/http_cache_key.dart';
import 'package:mobile_flutter_core/core/network/cache/offline_first_sync.dart';
import 'package:mobile_flutter_core/core/network/interceptors/error_interceptor.dart';
import 'package:mobile_flutter_core/core/pagination/pagination.dart';
import 'package:mobile_flutter_core/features/products/data/datasources/product_api.dart';
import 'package:mobile_flutter_core/features/products/data/repositories/product_repository_impl.dart';
import 'package:mobile_flutter_core/features/products/domain/entities/product.dart';

import '../../helpers/fake_http_adapter.dart';

/// Server giả theo hợp đồng của dummyjson.com/products.
class _FakeProductServer {
  new() : total = 45;

  final int total;
  bool online = true;
  final deleted = <int>{};
  final titles = <int, String>{};

  Map<String, dynamic> product(int id) => {
    'id': id,
    'title': titles[id] ?? 'P$id',
    'description': 'desc $id',
    'category': 'beauty',
    'price': 10, // số nguyên: kiểm tra DTO đổi được sang double
    'stock': 5,
    'rating': 4.5,
    'thumbnail': 'https://img.test/$id.png',
  };

  Future<ResponseBody> handle(RequestOptions o) async {
    if (!online) return await offline(o);
    final segments = o.uri.pathSegments;
    final id = segments.length > 1 ? int.tryParse(segments[1]) : null;

    switch ((o.method, segments)) {
      case ('GET', ['products']):
        final skip = int.parse('${o.queryParameters['skip']}');
        final limit = int.parse('${o.queryParameters['limit']}');
        final ids = [
          for (var i = skip + 1; i <= total && i <= skip + limit; i++)
            if (!deleted.contains(i)) i,
        ];
        return jsonBody({
          'products': [for (final i in ids) product(i)],
          'total': total,
          'skip': skip,
          'limit': limit,
        });
      case ('GET', ['products', 'category-list']):
        return jsonBody(['beauty', 'groceries']);
      case ('GET', ['products', _]) when id != null && id <= total:
        return jsonBody(product(id));
      case ('POST', ['products', 'add']):
        return jsonBody({'id': 999, ...(o.data as Map<String, dynamic>)});
      case ('PUT', ['products', _]) when id != null:
        titles[id] = (o.data as Map<String, dynamic>)['title'] as String;
        return jsonBody(product(id));
      case ('DELETE', ['products', _]) when id != null:
        return jsonBody({...product(id), 'isDeleted': true});
    }
    return jsonBody({'message': 'not found'}, status: 404);
  }
}

void main() {
  late AppDatabase db;
  late _FakeProductServer server;
  late FakeHttpAdapter adapter;
  late ProductRepositoryImpl repository;
  late DateTime now;

  const draft = ProductDraft(
    title: 'Edited',
    description: 'new desc',
    category: 'beauty',
    price: 12.5,
    stock: 3,
  );

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime(2026, 1, 1, 12);
    server = _FakeProductServer();
    adapter = FakeHttpAdapter(server.handle);

    final store = DriftCacheStore(db.httpCacheDao);
    final cacheOptions = CacheOptions(
      store: store,
      keyBuilder: HttpCacheKey.build,
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter
      ..interceptors.addAll([
        DioCacheInterceptor(options: cacheOptions),
        ErrorInterceptor(),
      ]);

    repository = ProductRepositoryImpl(
      api: ProductApi(dio),
      client: ApiClient(dio, cacheOptions: cacheOptions, cacheStore: store),
      dao: db.productsDao,
      sync: OfflineFirstSync(db.syncMetadataDao, clock: () => now),
      cacheOptions: cacheOptions,
      clock: () => now,
    );
  });

  tearDown(() => db.close());

  Future<PageResult<Product, int>> page(int offset, {bool force = false}) =>
      repository
          .getPage(offset: offset, limit: 20, forceRefresh: force)
          .then((r) => r.valueOrNull!);

  test('syncs pages into the DB and paginates using the total', () async {
    final first = await page(0);
    expect(first.items.map((p) => p.id), List.generate(20, (i) => i + 1));
    expect(first.items.first.price, 10.0);
    expect(first.nextKey, 20);

    final last = await page(40);
    expect(last.items, hasLength(5));
    expect(last.nextKey, isNull);
  });

  test('fresh page is read from the DB without network', () async {
    await page(0);
    expect(adapter.calls, 1);

    await page(0);
    expect(adapter.calls, 1);

    now = now.add(const Duration(minutes: 10));
    await page(0);
    expect(adapter.calls, 2, reason: 'stale page is synced again');

    await page(0, force: true);
    expect(adapter.calls, 3, reason: 'pull-to-refresh always hits network');
  });

  test('offline: serves synced pages, fails when nothing is stored', () async {
    await page(0);
    server.online = false;
    now = now.add(const Duration(hours: 1));

    final cached = await page(0);
    expect(cached.items, hasLength(20));
    expect(cached.nextKey, 20, reason: 'total remembered from last sync');

    final missing = await repository.getPage(offset: 20, limit: 20);
    expect(missing.failureOrNull, isA<NetworkFailure>());
  });

  test('items removed on the server disappear after re-sync', () async {
    await page(0);
    server.deleted.add(2);
    final refreshed = await page(0, force: true);
    expect(refreshed.items.map((p) => p.id), isNot(contains(2)));
  });

  test('update keeps the list position, delete removes the row', () async {
    await page(0);

    final updated = await repository.update(3, draft);
    expect(updated.valueOrNull?.title, 'Edited');
    expect((await page(0)).items[2].title, 'Edited');

    expect(await repository.delete(3), isA<Success<void>>());
    expect((await page(0)).items.map((p) => p.id), isNot(contains(3)));
    expect(await repository.watchProduct(3).first, isNull);
  });

  test('create stores the new product locally', () async {
    final created = await repository.create(draft);
    expect(created.valueOrNull?.id, 999);
    expect((await repository.watchProduct(999).first)?.title, 'Edited');
  });

  test('syncProduct maps 404 to ServerFailure', () async {
    final result = await repository.syncProduct(12345);
    expect(
      result.failureOrNull,
      isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 404),
    );
  });

  test('categories use the HTTP cache (cacheFirst)', () async {
    expect((await repository.getCategories()).valueOrNull, [
      'beauty',
      'groceries',
    ]);
    await repository.getCategories();
    expect(adapter.calls, 1);
  });
}
