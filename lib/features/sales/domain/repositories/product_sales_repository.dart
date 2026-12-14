import '../entities/product_sales_entity.dart';

abstract class ProductSalesRepository {
  Future<List<ProductSalesEntity>> getProductSales(int machineId);
}
