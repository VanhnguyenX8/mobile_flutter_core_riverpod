// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductDto _$ProductDtoFromJson(Map<String, dynamic> json) => ProductDto(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  category: json['category'] as String,
  price: (json['price'] as num).toDouble(),
  description: json['description'] as String? ?? '',
  stock: (json['stock'] as num?)?.toInt() ?? 0,
  rating: (json['rating'] as num?)?.toDouble(),
  thumbnail: json['thumbnail'] as String?,
);

ProductPageDto _$ProductPageDtoFromJson(Map<String, dynamic> json) =>
    ProductPageDto(
      products: (json['products'] as List<dynamic>)
          .map((e) => ProductDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      total: (json['total'] as num).toInt(),
      skip: (json['skip'] as num).toInt(),
      limit: (json['limit'] as num).toInt(),
    );

Map<String, dynamic> _$ProductRequestDtoToJson(ProductRequestDto instance) =>
    <String, dynamic>{
      'title': instance.title,
      'description': instance.description,
      'category': instance.category,
      'price': instance.price,
      'stock': instance.stock,
    };
