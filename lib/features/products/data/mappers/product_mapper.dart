import 'package:drift/drift.dart';
import 'package:mobile_flutter_core/core/database/app_database.dart';
import 'package:mobile_flutter_core/features/products/data/dtos/product_dto.dart';
import 'package:mobile_flutter_core/features/products/domain/entities/product.dart';

extension ProductDtoMapper on ProductDto {
  /// [position] `null` thì giữ nguyên vị trí cũ trong danh sách (nếu có).
  ProductsCompanion toCompanion({required DateTime updatedAt, int? position}) {
    return ProductsCompanion(
      id: Value(id),
      title: Value(title),
      description: Value(description),
      category: Value(category),
      price: Value(price),
      stock: Value(stock),
      rating: Value(rating),
      thumbnailUrl: Value(thumbnail),
      listPosition: position == null ? const Value.absent() : Value(position),
      updatedAt: Value(updatedAt),
    );
  }
}

extension ProductRowMapper on ProductRow {
  Product toEntity() => Product(
    id: id,
    title: title,
    description: description,
    category: category,
    price: price,
    stock: stock,
    rating: rating,
    thumbnailUrl: thumbnailUrl,
  );
}

extension ProductDraftMapper on ProductDraft {
  ProductRequestDto toRequest() => ProductRequestDto(
    title: title,
    description: description,
    category: category,
    price: price,
    stock: stock,
  );
}
