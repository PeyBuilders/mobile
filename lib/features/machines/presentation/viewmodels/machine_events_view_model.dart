import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../domain/entities/machine_event_entity.dart';
import '../../domain/usecases/get_machine_events_usecase.dart';

class MachineEventsViewModel extends PollingViewModel<List<MachineEventEntity>> {
  MachineEventsViewModel({required GetMachineEventsUseCase getEvents, required this.machineId})
    : _getEvents = getEvents;

  final GetMachineEventsUseCase _getEvents;
  final int machineId;

  @override
  Future<List<MachineEventEntity>> fetch() => _getEvents(machineId);
}
