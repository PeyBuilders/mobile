import '../../domain/entities/product_sales_entity.dart';
import '../../domain/repositories/product_sales_repository.dart';
import '../datasources/product_sales_remote_datasource.dart';

class ProductSalesRepositoryImpl implements ProductSalesRepository {
  ProductSalesRepositoryImpl(this._datasource);

  final ProductSalesRemoteDatasource _datasource;

  @override
  Future<List<ProductSalesEntity>> getProductSales(int machineId) async =>
      (await _datasource.getProductSales(machineId)).map((dto) => dto.toEntity()).toList();
}
