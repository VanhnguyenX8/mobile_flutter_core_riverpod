import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';

@freezed
abstract class Product with _$Product {
  const factory({
    required int id,
    required String title,
    required String description,
    required String category,
    required double price,
    required int stock,
    double? rating,
    String? thumbnailUrl,
  }) = _Product;
}

/// Dữ liệu user nhập khi tạo/sửa product.
@freezed
abstract class ProductDraft with _$ProductDraft {
  const factory({
    required String title,
    required String description,
    required String category,
    required double price,
    required int stock,
  }) = _ProductDraft;

  factory fromProduct(Product product) => ProductDraft(
    title: product.title,
    description: product.description,
    category: product.category,
    price: product.price,
    stock: product.stock,
  );
}
