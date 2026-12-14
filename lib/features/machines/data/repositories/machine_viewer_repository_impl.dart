import '../../domain/entities/machine_viewer_entity.dart';
import '../../domain/repositories/machine_viewer_repository.dart';
import '../datasources/machine_viewer_remote_datasource.dart';
import '../dtos/add_machine_viewer_request_dto.dart';

class MachineViewerRepositoryImpl implements MachineViewerRepository {
  MachineViewerRepositoryImpl(this._datasource);

  final MachineViewerRemoteDatasource _datasource;

  @override
  Future<List<MachineViewerEntity>> getViewers(int machineId) async =>
      (await _datasource.getViewers(machineId)).map((dto) => dto.toEntity()).toList();

  @override
  Future<void> addViewer(int machineId, String email) =>
      _datasource.addViewer(machineId, AddMachineViewerRequestDto(email: email));

  @override
  Future<void> removeViewer(int machineId, int userId) =>
      _datasource.removeViewer(machineId, userId);
}
