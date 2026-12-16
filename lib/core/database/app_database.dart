import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:mobile_flutter_core/core/database/app_database.steps.dart';
import 'package:mobile_flutter_core/core/database/daos/http_cache_dao.dart';
import 'package:mobile_flutter_core/core/database/daos/products_dao.dart';
import 'package:mobile_flutter_core/core/database/daos/sync_metadata_dao.dart';
import 'package:mobile_flutter_core/core/database/tables/http_cache_table.dart';
import 'package:mobile_flutter_core/core/database/tables/products_table.dart';
import 'package:mobile_flutter_core/core/database/tables/sync_metadata_table.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_database.g.dart';

/// Database cục bộ, là single source of truth cho dữ liệu offline-first.
///
/// Khi thêm hoặc sửa bảng: tăng [schemaVersion], thêm một nhánh migration
/// trong [migration], rồi chạy
/// `dart run drift_dev make-migrations` để sinh test migration
/// (xem docs/database.md).
@DriftDatabase(
  tables: [SyncMetadata, HttpCacheEntries, Products],
  daos: [SyncMetadataDao, HttpCacheDao, ProductsDao],
)
class AppDatabase extends _$AppDatabase {
  new(super.e);

  /// Mở database trên thiết bị (file `app_db.sqlite` trong thư mục
  /// application documents). Mỗi flavor có app id riêng nên DB tách biệt.
  factory open() => AppDatabase(
    driftDatabase(
      name: 'app_db',
      native: const DriftNativeOptions(shareAcrossIsolates: true),
    ),
  );

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      from1To2: (m, schema) async {
        await m.createTable(schema.httpCacheEntries);
      },
      from2To3: (m, schema) async {
        await m.createTable(schema.products);
        await m.createIndex(schema.productsListPosition);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Xoá toàn bộ dữ liệu người dùng, kể cả HTTP cache (gọi khi logout).
  /// Giữ nguyên schema.
  Future<void> clearAllData() {
    return transaction(() async {
      for (final table in allTables) {
        await delete(table).go();
      }
    });
  }
}

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
}

@Riverpod(keepAlive: true)
SyncMetadataDao syncMetadataDao(Ref ref) =>
    ref.watch(appDatabaseProvider).syncMetadataDao;

@Riverpod(keepAlive: true)
HttpCacheDao httpCacheDao(Ref ref) =>
    ref.watch(appDatabaseProvider).httpCacheDao;

@Riverpod(keepAlive: true)
ProductsDao productsDao(Ref ref) => ref.watch(appDatabaseProvider).productsDao;
