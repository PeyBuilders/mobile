import '../entities/lane_entity.dart';
import '../repositories/inventory_repository.dart';

class RestockLaneUseCase {
  final InventoryRepository _repository;
  RestockLaneUseCase(this._repository);

  Future<LaneEntity> call(int laneId, int stock) => _repository.restock(laneId, stock);
}
