import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../domain/entities/machine_viewer_entity.dart';
import '../../domain/usecases/add_machine_viewer_usecase.dart';
import '../../domain/usecases/get_machine_viewers_usecase.dart';
import '../../domain/usecases/remove_machine_viewer_usecase.dart';

class MachineViewersViewModel extends PollingViewModel<List<MachineViewerEntity>> {
  MachineViewersViewModel({
    required GetMachineViewersUseCase getViewers,
    required AddMachineViewerUseCase addViewer,
    required RemoveMachineViewerUseCase removeViewer,
    required this.machineId,
  }) : _getViewers = getViewers,
       _addViewer = addViewer,
       _removeViewer = removeViewer;

  final GetMachineViewersUseCase _getViewers;
  final AddMachineViewerUseCase _addViewer;
  final RemoveMachineViewerUseCase _removeViewer;
  final int machineId;

  @override
  Future<List<MachineViewerEntity>> fetch() => _getViewers(machineId);

  Future<bool> add(String email) => submit(() => _addViewer(machineId, email));

  Future<bool> remove(int userId) => submit(() => _removeViewer(machineId, userId));
}
