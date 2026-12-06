import '../entities/sale_entity.dart';
import '../repositories/sales_repository.dart';

class GetSaleUseCase {
  final SalesRepository _repository;
  GetSaleUseCase(this._repository);

  Future<SaleEntity> call(int id) => _repository.getSale(id);
}
