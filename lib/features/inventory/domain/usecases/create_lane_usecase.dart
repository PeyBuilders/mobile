import '../repositories/lane_repository.dart';

class CreateLaneUseCase {
  CreateLaneUseCase(this._repository);

  final LaneRepository _repository;

  Future<void> call(int machineId, int laneNumber, int capacity, int lowStockThreshold) =>
      _repository.createLane(machineId, laneNumber, capacity, lowStockThreshold);
}
