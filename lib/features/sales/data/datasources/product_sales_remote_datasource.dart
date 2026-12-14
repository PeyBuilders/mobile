import '../dtos/product_sales_response_dto.dart';

abstract class ProductSalesRemoteDatasource {
  Future<List<ProductSalesResponseDto>> getProductSales(int machineId);
}
