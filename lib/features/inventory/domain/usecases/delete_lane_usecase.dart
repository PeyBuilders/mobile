import '../repositories/lane_repository.dart';

class DeleteLaneUseCase {
  DeleteLaneUseCase(this._repository);

  final LaneRepository _repository;

  Future<void> call(int machineId, int laneId) => _repository.deleteLane(machineId, laneId);
}
