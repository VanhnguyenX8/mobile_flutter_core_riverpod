import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';
import 'package:mobile_flutter_core/core/error/app_exception.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/core/network/cache/offline_first_sync.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late OfflineFirstSync sync;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    now = DateTime.utc(2026, 12, 16, 9);
    sync = OfflineFirstSync(db.syncMetadataDao, clock: () => now);
  });

  tearDown(() => db.close());

  const maxAge = Duration(minutes: 5);

  test('syncs when never synced, skips when fresh, syncs when stale', () async {
    var fetches = 0;
    Future<String?> fetch() async {
      fetches++;
      return 'cursor-$fetches';
    }

    expect(
      await sync.syncIfStale('products', maxAge: maxAge, fetch: fetch),
      const Success(SyncOutcome.synced),
    );
    expect(
      await sync.syncIfStale('products', maxAge: maxAge, fetch: fetch),
      const Success(SyncOutcome.skippedFresh),
    );

    now = now.add(const Duration(minutes: 6));
    await sync.syncIfStale('products', maxAge: maxAge, fetch: fetch);

    expect(fetches, 2);
    expect(await sync.lastCursor('products'), 'cursor-2');
  });

  test('force bypasses freshness', () async {
    var fetches = 0;
    Future<String?> fetch() async {
      fetches++;
      return null;
    }

    await sync.syncIfStale('p', maxAge: maxAge, fetch: fetch);
    await sync.syncIfStale('p', maxAge: maxAge, fetch: fetch, force: true);

    expect(fetches, 2);
  });

  test('concurrent calls for the same key share one fetch', () async {
    var fetches = 0;
    final gate = Completer<void>();
    Future<String?> fetch() async {
      fetches++;
      await gate.future;
      return null;
    }

    final a = sync.syncIfStale('p', maxAge: maxAge, fetch: fetch);
    final b = sync.syncIfStale('p', maxAge: maxAge, fetch: fetch);
    gate.complete();
    await Future.wait([a, b]);

    expect(fetches, 1);
  });

  test('failed fetch returns Err and does not mark as synced', () async {
    final result = await sync.syncIfStale(
      'p',
      maxAge: maxAge,
      fetch: () async => throw const NetworkException(),
    );

    expect(result.failureOrNull, isA<NetworkFailure>());
    expect(await db.syncMetadataDao.find('p'), isNull);
  });
}
