import '../../../../core/utils/geo_point.dart';
import '../repositories/machine_repository.dart';

class UpdateMachineUseCase {
  UpdateMachineUseCase(this._repository);

  final MachineRepository _repository;

  Future<void> call(int machineId, String name, String location, {GeoPoint? point}) =>
      _repository.updateMachine(machineId, name, location, point: point);
}
