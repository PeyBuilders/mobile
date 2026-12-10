import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._datasource);

  final ProductRemoteDatasource _datasource;

  @override
  Future<List<ProductEntity>> getProducts() async =>
      (await _datasource.getProducts()).map((dto) => dto.toEntity()).toList();

  @override
  Future<void> saveProduct(Map<String, String> values, {int? id}) =>
      _datasource.saveProduct(values, id: id);

  @override
  Future<void> setProductActive(int id, bool active) => _datasource.setProductActive(id, active);

  @override
  Future<void> deleteProduct(int id) => _datasource.deleteProduct(id);
}
