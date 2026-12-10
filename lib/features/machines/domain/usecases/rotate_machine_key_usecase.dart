import '../entities/machine_key_entity.dart';
import '../repositories/machine_repository.dart';

class RotateMachineKeyUseCase {
  RotateMachineKeyUseCase(this._repository);

  final MachineRepository _repository;

  Future<MachineKeyEntity> call(int machineId) => _repository.rotateKey(machineId);
}
