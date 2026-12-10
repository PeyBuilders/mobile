import '../entities/machine_entity.dart';
import '../repositories/machine_repository.dart';

class GetMachineUseCase {
  GetMachineUseCase(this._repository);

  final MachineRepository _repository;

  Future<MachineEntity> call(int machineId) => _repository.getMachine(machineId);
}
