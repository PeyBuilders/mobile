import '../../../../core/utils/money.dart';

class ProductSalesEntity {
  const ProductSalesEntity({
    required this.productId,
    required this.productName,
    required this.unitsSold,
    required this.revenue,
  });

  final int productId;
  final String productName;
  final int unitsSold;
  final Money revenue;
}
