import '../repositories/lane_repository.dart';

class ClearLaneProductUseCase {
  ClearLaneProductUseCase(this._repository);

  final LaneRepository _repository;

  Future<void> call(int machineId, int laneId) => _repository.clearProduct(machineId, laneId);
}
