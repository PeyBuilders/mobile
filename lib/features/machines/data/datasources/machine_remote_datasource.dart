import '../../../../core/utils/geo_point.dart';
import '../dtos/dashboard_machine_response_dto.dart';
import '../dtos/machine_event_response_dto.dart';
import '../dtos/machine_key_response_dto.dart';
import '../dtos/machine_response_dto.dart';

abstract class MachineRemoteDatasource {
  Future<List<DashboardMachineResponseDto>> getDashboardMachines();
  Future<List<MachineResponseDto>> getMachines();
  Future<MachineResponseDto> getMachine(int machineId);
  Future<MachineKeyResponseDto> createMachine(String name, String location);
  Future<void> updateMachine(int machineId, String name, String location, {GeoPoint? point});
  Future<void> setMachineActive(int machineId, bool active);
  Future<MachineKeyResponseDto> rotateKey(int machineId);
  Future<List<MachineEventResponseDto>> getEvents(int machineId);
}
