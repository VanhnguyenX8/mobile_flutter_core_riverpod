import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  final syncedAt = DateTime.utc(2026, 12, 16, 10);

  test('markSynced inserts then updates the same key', () async {
    final dao = db.syncMetadataDao;

    await dao.markSynced('products', syncedAt: syncedAt, cursor: 'c1');
    await dao.markSynced(
      'products',
      syncedAt: syncedAt.add(const Duration(hours: 1)),
      cursor: 'c2',
    );

    final entry = await dao.find('products');
    expect(entry?.cursor, 'c2');
    expect(entry?.lastSyncedAt, syncedAt.add(const Duration(hours: 1)));
  });

  test('isStale is true when never synced or older than maxAge', () async {
    final dao = db.syncMetadataDao;
    const maxAge = Duration(minutes: 30);

    expect(
      await dao.isStale('products', maxAge: maxAge, now: syncedAt),
      isTrue,
    );

    await dao.markSynced('products', syncedAt: syncedAt);

    expect(
      await dao.isStale(
        'products',
        maxAge: maxAge,
        now: syncedAt.add(const Duration(minutes: 10)),
      ),
      isFalse,
    );
    expect(
      await dao.isStale(
        'products',
        maxAge: maxAge,
        now: syncedAt.add(const Duration(hours: 1)),
      ),
      isTrue,
    );
  });

  test('removeByPrefix only removes matching keys', () async {
    final dao = db.syncMetadataDao;
    for (final key in ['products:1', 'products:2', 'productsX', 'orders:1']) {
      await dao.markSynced(key, syncedAt: syncedAt);
    }

    final removed = await dao.removeByPrefix('products:');

    expect(removed, 2);
    expect(await dao.find('productsX'), isNotNull);
    expect(await dao.find('orders:1'), isNotNull);
  });

  test('clearAllData empties every table', () async {
    await db.syncMetadataDao.markSynced('a', syncedAt: syncedAt);

    await db.clearAllData();

    expect(await db.syncMetadataDao.find('a'), isNull);
  });
}
