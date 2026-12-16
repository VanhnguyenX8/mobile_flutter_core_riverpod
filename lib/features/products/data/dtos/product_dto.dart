import 'package:json_annotation/json_annotation.dart';

part 'product_dto.g.dart';

/// Product theo format của backend (dummyjson.com/docs/products).
@JsonSerializable(createToJson: false)
class ProductDto {
  const new({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    this.description = '',
    this.stock = 0,
    this.rating,
    this.thumbnail,
  });

  factory fromJson(Map<String, dynamic> json) => _$ProductDtoFromJson(json);

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final int stock;
  final double? rating;
  final String? thumbnail;
}

/// Một trang của `GET /products?limit=&skip=`.
@JsonSerializable(createToJson: false)
class ProductPageDto {
  const new({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory fromJson(Map<String, dynamic> json) => _$ProductPageDtoFromJson(json);

  final List<ProductDto> products;
  final int total;
  final int skip;
  final int limit;
}

/// Body của `POST /products/add` và `PUT /products/{id}`.
@JsonSerializable(createFactory: false)
class ProductRequestDto {
  const new({
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.stock,
  });

  final String title;
  final String description;
  final String category;
  final double price;
  final int stock;

  Map<String, dynamic> toJson() => _$ProductRequestDtoToJson(this);
}
