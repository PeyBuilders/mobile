import '../entities/product_sales_entity.dart';
import '../repositories/product_sales_repository.dart';

class GetProductSalesUseCase {
  GetProductSalesUseCase(this._repository);

  final ProductSalesRepository _repository;

  Future<List<ProductSalesEntity>> call(int machineId) => _repository.getProductSales(machineId);
}
