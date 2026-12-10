import '../repositories/lane_repository.dart';

class UpdateLaneUseCase {
  UpdateLaneUseCase(this._repository);

  final LaneRepository _repository;

  Future<void> call(int machineId, int laneId, int capacity, int lowStockThreshold) =>
      _repository.updateLane(machineId, laneId, capacity, lowStockThreshold);
}
