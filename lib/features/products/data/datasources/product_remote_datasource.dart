import '../dtos/product_response_dto.dart';

abstract class ProductRemoteDatasource {
  Future<List<ProductResponseDto>> getProducts();
  Future<void> saveProduct(Map<String, String> values, {int? id});
  Future<void> setProductActive(int id, bool active);
  Future<void> deleteProduct(int id);
}
