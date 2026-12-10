import '../entities/stock_movement_entity.dart';
import '../repositories/inventory_repository.dart';

class GetMovementsUseCase {
  GetMovementsUseCase(this._repository);

  final InventoryRepository _repository;

  Future<List<StockMovementEntity>> call(int machineId, int laneId) =>
      _repository.getMovements(machineId, laneId);
}
