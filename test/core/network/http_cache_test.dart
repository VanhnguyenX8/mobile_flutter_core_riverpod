import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';
import 'package:mobile_flutter_core/core/network/api_client.dart';
import 'package:mobile_flutter_core/core/network/cache/cache_policy.dart';
import 'package:mobile_flutter_core/core/network/cache/drift_cache_store.dart';
import 'package:mobile_flutter_core/core/network/cache/http_cache_key.dart';
import 'package:mobile_flutter_core/core/network/cache/http_cache_manager.dart';

import '../../helpers/fake_http_adapter.dart';

void main() {
  const baseUrl = 'https://api.test/v1';
  late AppDatabase db;
  late FakeHttpAdapter adapter;
  late ApiClient api;
  late HttpCacheManager cache;
  var version = 0;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    final store = DriftCacheStore(db.httpCacheDao);
    final options = CacheOptions(store: store, keyBuilder: HttpCacheKey.build);
    version = 0;
    adapter = FakeHttpAdapter((o) async => jsonBody({'v': ++version}));
    final dio = Dio(BaseOptions(baseUrl: baseUrl))
      ..httpClientAdapter = adapter
      ..interceptors.add(DioCacheInterceptor(options: options));
    api = ApiClient(dio, cacheOptions: options, cacheStore: store);
    cache = HttpCacheManager(store, db.httpCacheDao, baseUrl: baseUrl);
  });

  tearDown(() => db.close());

  Future<int> getV(String path, AppCachePolicy policy) async {
    final res = await api.get<Map<String, dynamic>>(path, policy: policy);
    return res.data!['v'] as int;
  }

  test('networkOnly always hits the network and stores nothing', () async {
    expect(await getV('/p', AppCachePolicy.networkOnly), 1);
    expect(await getV('/p', AppCachePolicy.networkOnly), 2);
    expect(await db.httpCacheDao.all(), isEmpty);
  });

  test('cacheFirst serves the stored response without network', () async {
    expect(await getV('/p', AppCachePolicy.cacheFirst), 1);
    expect(await getV('/p', AppCachePolicy.cacheFirst), 1);
    expect(adapter.calls, 1);
  });

  test('networkFirst refreshes, then falls back to cache offline', () async {
    expect(await getV('/p', AppCachePolicy.networkFirst), 1);
    expect(await getV('/p', AppCachePolicy.networkFirst), 2);

    adapter.handler = offline;
    expect(await getV('/p', AppCachePolicy.networkFirst), 2);
  });

  test('staleWhileRevalidate emits cached then fresh', () async {
    await getV('/p', AppCachePolicy.networkFirst);

    final values = await api
        .getStaleWhileRevalidate<Map<String, dynamic>>('/p')
        .map((r) => r.data!['v'])
        .toList();

    expect(values, [1, 2]);
  });

  test('staleWhileRevalidate offline with cache emits only cache', () async {
    await getV('/p', AppCachePolicy.networkFirst);
    adapter.handler = offline;

    final values = await api
        .getStaleWhileRevalidate<Map<String, dynamic>>('/p')
        .map((r) => r.data!['v'])
        .toList();

    expect(values, [1]);
  });

  test('cache key ignores query parameter order', () async {
    await api.get<dynamic>(
      '/p',
      query: {'b': 2, 'a': 1},
      policy: AppCachePolicy.cacheFirst,
    );
    await api.get<dynamic>(
      '/p',
      query: {'a': 1, 'b': 2},
      policy: AppCachePolicy.cacheFirst,
    );

    expect(adapter.calls, 1);
  });

  test('invalidate by key, by prefix and clearAll', () async {
    for (final path in ['/products', '/products/1', '/products-x', '/me']) {
      await getV(path, AppCachePolicy.cacheFirst);
    }

    await cache.invalidate('/me');
    await cache.invalidatePrefix('/products');

    final urls = (await db.httpCacheDao.all()).map((e) => e.url).toList();
    expect(urls, ['$baseUrl/products-x']);

    await cache.clearAll();
    expect(await db.httpCacheDao.all(), isEmpty);
  });

  test('purgeOutdatedVersions removes entries of other versions', () async {
    await getV('/p', AppCachePolicy.cacheFirst);
    final current = (await db.httpCacheDao.all()).single;
    await db.httpCacheDao.upsert(
      current.copyWith(cacheKey: 'v0|GET old').toCompanion(true),
    );

    expect(await cache.purgeOutdatedVersions(), 1);
    expect((await db.httpCacheDao.all()).single.cacheKey, current.cacheKey);
  });
}
