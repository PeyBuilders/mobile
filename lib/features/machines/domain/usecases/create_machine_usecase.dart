import '../entities/machine_key_entity.dart';
import '../repositories/machine_repository.dart';

class CreateMachineUseCase {
  CreateMachineUseCase(this._repository);

  final MachineRepository _repository;

  Future<MachineKeyEntity> call(String name, String location) =>
      _repository.createMachine(name, location);
}
