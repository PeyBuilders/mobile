import '../../domain/entities/product_entity.dart';

class ProductResponseDto {
  const ProductResponseDto(this._entity);

  factory ProductResponseDto.fromJson(Map<String, dynamic> json) => ProductResponseDto(
    ProductEntity(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
      active: json['active'] as bool,
    ),
  );

  final ProductEntity _entity;

  ProductEntity toEntity() => _entity;
}
