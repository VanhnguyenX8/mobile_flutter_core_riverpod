import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/core/pagination/pagination.dart';
import 'package:mobile_flutter_core/features/products/domain/entities/product.dart';

/// Products theo mô hình offline-first: DB cục bộ là nguồn dữ liệu duy nhất
/// cho UI, network chỉ đồng bộ vào DB.
abstract interface class ProductRepository {
  /// Một trang danh sách (offset pagination).
  ///
  /// Trang được đồng bộ từ server khi đã cũ hơn `maxAge` (hoặc khi
  /// [forceRefresh]), rồi đọc từ DB. Mất mạng mà DB có dữ liệu thì trả bản
  /// trong DB.
  Future<Result<PageResult<Product, int>>> getPage({
    required int offset,
    required int limit,
    bool forceRefresh = false,
  });

  /// `true` nếu trang đầu (cỡ [pageSize]) đã cũ, cần đồng bộ lại.
  Future<bool> isListStale({required int pageSize});

  /// Phát product từ DB mỗi khi nó thay đổi. `null` khi chưa có hoặc đã xoá.
  Stream<Product?> watchProduct(int id);

  /// Đồng bộ một product từ server vào DB (bỏ qua nếu còn mới).
  Future<Result<Product>> syncProduct(int id, {bool force = false});

  Future<Result<List<String>>> getCategories();

  Future<Result<Product>> create(ProductDraft draft);

  Future<Result<Product>> update(int id, ProductDraft draft);

  Future<Result<void>> delete(int id);
}
