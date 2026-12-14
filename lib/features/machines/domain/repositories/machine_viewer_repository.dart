import '../entities/machine_viewer_entity.dart';

abstract class MachineViewerRepository {
  Future<List<MachineViewerEntity>> getViewers(int machineId);

  Future<void> addViewer(int machineId, String email);

  Future<void> removeViewer(int machineId, int userId);
}
