import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../dtos/add_machine_viewer_request_dto.dart';
import '../dtos/machine_viewer_response_dto.dart';
import 'machine_viewer_remote_datasource.dart';

class MachineViewerRemoteDatasourceImpl implements MachineViewerRemoteDatasource {
  MachineViewerRemoteDatasourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<MachineViewerResponseDto>> getViewers(int machineId) => apiCall(() async {
    final response = await _dio.get<dynamic>('/machines/$machineId/viewers');
    return (response.data as List)
        .map((json) => MachineViewerResponseDto.fromJson(json as Map<String, dynamic>))
        .toList();
  });

  @override
  Future<void> addViewer(int machineId, AddMachineViewerRequestDto request) => apiCall(() async {
    await _dio.post<dynamic>('/machines/$machineId/viewers', data: request.toJson());
  });

  @override
  Future<void> removeViewer(int machineId, int userId) => apiCall(() async {
    await _dio.delete<dynamic>('/machines/$machineId/viewers/$userId');
  });
}
