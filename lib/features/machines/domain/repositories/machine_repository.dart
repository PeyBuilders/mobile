import '../../../../core/utils/geo_point.dart';
import '../entities/dashboard_machine_entity.dart';
import '../entities/machine_entity.dart';
import '../entities/machine_event_entity.dart';
import '../entities/machine_key_entity.dart';

abstract class MachineRepository {
  Future<List<DashboardMachineEntity>> getDashboardMachines();
  Future<List<MachineEntity>> getMachines();
  Future<MachineEntity> getMachine(int machineId);
  Future<MachineKeyEntity> createMachine(String name, String location);
  Future<void> updateMachine(int machineId, String name, String location, {GeoPoint? point});
  Future<void> setMachineActive(int machineId, bool active);
  Future<MachineKeyEntity> rotateKey(int machineId);
  Future<List<MachineEventEntity>> getEvents(int machineId);
}
