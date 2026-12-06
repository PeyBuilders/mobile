import '../entities/sale_entity.dart';
import '../repositories/sales_repository.dart';

class ResolveSaleUseCase {
  final SalesRepository _repository;
  ResolveSaleUseCase(this._repository);

  Future<SaleEntity> call(int id) => _repository.resolveSale(id);
}
