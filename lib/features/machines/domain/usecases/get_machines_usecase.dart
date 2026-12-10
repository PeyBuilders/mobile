import '../entities/machine_entity.dart';
import '../repositories/machine_repository.dart';

class GetMachinesUseCase {
  GetMachinesUseCase(this._repository);

  final MachineRepository _repository;

  Future<List<MachineEntity>> call() => _repository.getMachines();
}
