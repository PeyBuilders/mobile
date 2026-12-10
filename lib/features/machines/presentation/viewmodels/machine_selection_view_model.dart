import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../domain/entities/dashboard_machine_entity.dart';
import '../../domain/usecases/get_dashboard_machines_usecase.dart';

/// Máquina que se está viendo en las pestañas.
class MachineSelectionViewModel extends PollingViewModel<List<DashboardMachineEntity>> {
  MachineSelectionViewModel({required GetDashboardMachinesUseCase getDashboardMachines})
    : _getDashboardMachines = getDashboardMachines;

  final GetDashboardMachinesUseCase _getDashboardMachines;
  int? _selectedId;

  List<DashboardMachineEntity> get machines => data ?? const [];

  DashboardMachineEntity? get selected {
    for (final machine in machines) {
      if (machine.id == _selectedId) return machine;
    }
    return machines.firstOrNull;
  }

  /// Un usuario que solo tiene acceso de lectura (jurado) no administra nada.
  bool get canManage => data != null && (machines.isEmpty || machines.any((m) => m.isOwner));

  void select(int machineId) {
    _selectedId = machineId;
    notifyListeners();
  }

  @override
  Future<List<DashboardMachineEntity>> fetch() => _getDashboardMachines();
}
