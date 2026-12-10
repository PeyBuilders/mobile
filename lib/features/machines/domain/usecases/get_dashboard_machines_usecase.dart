import '../entities/dashboard_machine_entity.dart';
import '../repositories/machine_repository.dart';

class GetDashboardMachinesUseCase {
  GetDashboardMachinesUseCase(this._repository);

  final MachineRepository _repository;

  Future<List<DashboardMachineEntity>> call() => _repository.getDashboardMachines();
}
