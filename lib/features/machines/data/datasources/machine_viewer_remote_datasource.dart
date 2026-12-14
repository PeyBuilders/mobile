import '../dtos/add_machine_viewer_request_dto.dart';
import '../dtos/machine_viewer_response_dto.dart';

abstract class MachineViewerRemoteDatasource {
  Future<List<MachineViewerResponseDto>> getViewers(int machineId);

  Future<void> addViewer(int machineId, AddMachineViewerRequestDto request);

  Future<void> removeViewer(int machineId, int userId);
}
