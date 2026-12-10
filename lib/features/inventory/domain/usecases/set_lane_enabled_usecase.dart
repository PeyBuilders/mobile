import '../repositories/lane_repository.dart';

class SetLaneEnabledUseCase {
  SetLaneEnabledUseCase(this._repository);

  final LaneRepository _repository;

  Future<void> call(int machineId, int laneId, bool enabled) =>
      _repository.setLaneEnabled(machineId, laneId, enabled);
}
