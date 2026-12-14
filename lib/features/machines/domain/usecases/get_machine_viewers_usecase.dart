import '../entities/machine_viewer_entity.dart';
import '../repositories/machine_viewer_repository.dart';

class GetMachineViewersUseCase {
  GetMachineViewersUseCase(this._repository);

  final MachineViewerRepository _repository;

  Future<List<MachineViewerEntity>> call(int machineId) => _repository.getViewers(machineId);
}
