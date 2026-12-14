import '../repositories/machine_viewer_repository.dart';

class RemoveMachineViewerUseCase {
  RemoveMachineViewerUseCase(this._repository);

  final MachineViewerRepository _repository;

  Future<void> call(int machineId, int userId) => _repository.removeViewer(machineId, userId);
}
