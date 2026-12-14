import '../repositories/machine_viewer_repository.dart';

class AddMachineViewerUseCase {
  AddMachineViewerUseCase(this._repository);

  final MachineViewerRepository _repository;

  Future<void> call(int machineId, String email) => _repository.addViewer(machineId, email);
}
