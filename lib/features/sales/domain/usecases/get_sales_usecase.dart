import '../entities/sale_entity.dart';
import '../repositories/sales_repository.dart';

class GetSalesUseCase {
  GetSalesUseCase(this._repository);

  final SalesRepository _repository;

  Future<List<SaleEntity>> call(int machineId, {int limit = 200}) =>
      _repository.getSales(machineId, limit: limit);
}
