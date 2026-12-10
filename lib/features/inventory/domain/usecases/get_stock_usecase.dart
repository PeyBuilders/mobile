import '../entities/lane_stock_entity.dart';
import '../repositories/inventory_repository.dart';

class GetStockUseCase {
  GetStockUseCase(this._repository);

  final InventoryRepository _repository;

  Future<List<LaneStockEntity>> call(int machineId) => _repository.getStock(machineId);
}
