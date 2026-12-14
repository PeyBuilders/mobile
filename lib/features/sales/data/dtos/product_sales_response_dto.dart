import '../../../../core/utils/money.dart';
import '../../domain/entities/product_sales_entity.dart';

class ProductSalesResponseDto {
  const ProductSalesResponseDto(this._entity);

  factory ProductSalesResponseDto.fromJson(Map<String, dynamic> json) => ProductSalesResponseDto(
    ProductSalesEntity(
      productId: json['productId'] as int,
      productName: json['productName'] as String,
      unitsSold: json['unitsSold'] as int,
      revenue: Money.fromJson(json['revenue']),
    ),
  );

  final ProductSalesEntity _entity;

  ProductSalesEntity toEntity() => _entity;
}
