import '../entities/lane_entity.dart';
import '../repositories/inventory_repository.dart';

class UpdateLaneUseCase {
  final InventoryRepository _repository;
  UpdateLaneUseCase(this._repository);

  Future<LaneEntity> call(int laneId, {required String productName, required double price}) =>
      _repository.updateLane(laneId, productName: productName, price: price);
}
