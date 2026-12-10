import '../entities/machine_event_entity.dart';
import '../repositories/machine_repository.dart';

class GetMachineEventsUseCase {
  GetMachineEventsUseCase(this._repository);

  final MachineRepository _repository;

  Future<List<MachineEventEntity>> call(int machineId) => _repository.getEvents(machineId);
}
