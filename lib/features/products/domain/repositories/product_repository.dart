import '../entities/product_entity.dart';

abstract class ProductRepository {
  Future<List<ProductEntity>> getProducts();
  Future<void> saveProduct(Map<String, String> values, {int? id});
  Future<void> setProductActive(int id, bool active);
  Future<void> deleteProduct(int id);
}
