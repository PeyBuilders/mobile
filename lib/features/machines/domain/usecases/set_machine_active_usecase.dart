import '../repositories/machine_repository.dart';

class SetMachineActiveUseCase {
  SetMachineActiveUseCase(this._repository);

  final MachineRepository _repository;

  Future<void> call(int machineId, bool active) => _repository.setMachineActive(machineId, active);
}
