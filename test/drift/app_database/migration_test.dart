// dart format width=80
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v3.dart' as v3;

/// Kiểm tra migration bằng các schema snapshot trong `drift_schemas/`.
/// Thêm version mới: chạy `dart run drift_dev make-migrations`, rồi bổ sung
/// test giữ dữ liệu nếu migration sửa bảng cũ.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('sync metadata survives migration from v1 to v3', () async {
    const syncedAt = '2026-01-01T00:00:00.000';
    const old = [
      v1.SyncMetadataData(
        resourceKey: 'products/list?offset=0&limit=20',
        lastSyncedAt: syncedAt,
        cursor: '194',
      ),
    ];
    const expected = [
      v3.SyncMetadataData(
        resourceKey: 'products/list?offset=0&limit=20',
        lastSyncedAt: syncedAt,
        cursor: '194',
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 3,
      createOld: v1.DatabaseAtV1.new,
      createNew: v3.DatabaseAtV3.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.syncMetadata, old);
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.syncMetadata).get(), expected);
      },
    );
  });
}
