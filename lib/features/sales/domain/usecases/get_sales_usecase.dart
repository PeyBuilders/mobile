import '../entities/sale_entity.dart';
import '../repositories/sales_repository.dart';

class GetSalesUseCase {
  final SalesRepository _repository;
  GetSalesUseCase(this._repository);

  Future<List<SaleEntity>> call(DateTime date) => _repository.getSales(date);
}
