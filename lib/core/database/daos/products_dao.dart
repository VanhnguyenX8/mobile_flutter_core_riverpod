import 'package:drift/drift.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';
import 'package:mobile_flutter_core/core/database/tables/products_table.dart';

part 'products_dao.g.dart';

@DriftAccessor(tables: [Products])
class ProductsDao extends DatabaseAccessor<AppDatabase>
    with _$ProductsDaoMixin {
  new(super.attachedDatabase);

  Stream<ProductRow?> watchById(int id) =>
      (select(products)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<ProductRow?> findById(int id) =>
      (select(products)..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Các phần tử có `listPosition` trong `[offset, offset + limit)`.
  Future<List<ProductRow>> page({required int offset, required int limit}) {
    final last = offset + limit - 1;
    return (select(products)
          ..where((t) => t.listPosition.isBetweenValues(offset, last))
          ..orderBy([(t) => OrderingTerm.asc(t.listPosition)]))
        .get();
  }

  /// Có phần tử nào ở vị trí `>= position` không (dùng khi offline để biết
  /// còn trang sau).
  Future<bool> hasPositionFrom(int position) async {
    final query = selectOnly(products)
      ..addColumns([products.id])
      ..where(products.listPosition.isBiggerOrEqualValue(position))
      ..limit(1);
    return (await query.get()).isNotEmpty;
  }

  /// Ghi một trang vừa tải từ server vào DB:
  /// 1. Gỡ vị trí của các phần tử đang chiếm khoảng `[offset, offset+limit)`
  ///    (phần tử đã bị xoá/di chuyển trên server sẽ không còn hiện ở đây).
  /// 2. Nếu đây là trang cuối, gỡ cả các vị trí phía sau (danh sách ngắn lại).
  /// 3. Upsert các phần tử mới, kèm vị trí.
  Future<void> replacePage({
    required int offset,
    required int limit,
    required List<ProductsCompanion> rows,
  }) {
    return transaction(() async {
      final isLastPage = rows.length < limit;
      await (update(products)..where(
            (t) => isLastPage
                ? t.listPosition.isBiggerOrEqualValue(offset)
                : t.listPosition.isBetweenValues(offset, offset + limit - 1),
          ))
          .write(const ProductsCompanion(listPosition: Value(null)));
      await batch((b) => b.insertAllOnConflictUpdate(products, rows));
    });
  }

  /// Upsert một phần tử. Cột nào `Value.absent()` (ví dụ `listPosition`) thì
  /// giữ nguyên giá trị cũ khi phần tử đã tồn tại.
  Future<void> upsert(ProductsCompanion row) =>
      into(products).insertOnConflictUpdate(row);

  Future<int> deleteById(int id) =>
      (delete(products)..where((t) => t.id.equals(id))).go();
}
