import '../../../../core/utils/geo_point.dart';
import '../../domain/entities/dashboard_machine_entity.dart';
import '../../domain/entities/machine_entity.dart';
import '../../domain/entities/machine_event_entity.dart';
import '../../domain/entities/machine_key_entity.dart';
import '../../domain/repositories/machine_repository.dart';
import '../datasources/machine_remote_datasource.dart';

class MachineRepositoryImpl implements MachineRepository {
  MachineRepositoryImpl(this._datasource);

  final MachineRemoteDatasource _datasource;

  @override
  Future<List<DashboardMachineEntity>> getDashboardMachines() async =>
      (await _datasource.getDashboardMachines()).map((dto) => dto.toEntity()).toList();

  @override
  Future<List<MachineEntity>> getMachines() async =>
      (await _datasource.getMachines()).map((dto) => dto.toEntity()).toList();

  @override
  Future<MachineEntity> getMachine(int machineId) async =>
      (await _datasource.getMachine(machineId)).toEntity();

  @override
  Future<MachineKeyEntity> createMachine(String name, String location) async =>
      (await _datasource.createMachine(name, location)).toEntity();

  @override
  Future<void> updateMachine(int machineId, String name, String location, {GeoPoint? point}) =>
      _datasource.updateMachine(machineId, name, location, point: point);

  @override
  Future<void> setMachineActive(int machineId, bool active) =>
      _datasource.setMachineActive(machineId, active);

  @override
  Future<MachineKeyEntity> rotateKey(int machineId) async =>
      (await _datasource.rotateKey(machineId)).toEntity();

  @override
  Future<List<MachineEventEntity>> getEvents(int machineId) async =>
      (await _datasource.getEvents(machineId)).map((dto) => dto.toEntity()).toList();
}
