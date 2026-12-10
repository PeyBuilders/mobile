import '../../../../core/utils/geo_point.dart';

import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../dtos/dashboard_machine_response_dto.dart';
import '../dtos/machine_event_response_dto.dart';
import '../dtos/machine_key_response_dto.dart';
import '../dtos/machine_response_dto.dart';
import 'machine_remote_datasource.dart';

class MachineRemoteDatasourceImpl implements MachineRemoteDatasource {
  MachineRemoteDatasourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<DashboardMachineResponseDto>> getDashboardMachines() => apiCall(() async {
    final response = await _dio.get<dynamic>('/dashboard/machines');
    return (response.data as List)
        .map((json) => DashboardMachineResponseDto.fromJson(json as Map<String, dynamic>))
        .toList();
  });

  @override
  Future<List<MachineResponseDto>> getMachines() => apiCall(() async {
    final response = await _dio.get<dynamic>('/machines');
    return (response.data as List)
        .map((json) => MachineResponseDto.fromJson(json as Map<String, dynamic>))
        .toList();
  });

  @override
  Future<MachineResponseDto> getMachine(int machineId) => apiCall(() async {
    final response = await _dio.get<dynamic>('/machines/$machineId');
    return MachineResponseDto.fromJson(response.data as Map<String, dynamic>);
  });

  @override
  Future<MachineKeyResponseDto> createMachine(String name, String location) => apiCall(() async {
    final response = await _dio.post<dynamic>(
      '/machines',
      data: {'name': name, 'locationName': location.isEmpty ? null : location},
    );
    return MachineKeyResponseDto.fromJson(response.data as Map<String, dynamic>);
  });

  @override
  Future<void> updateMachine(int machineId, String name, String location, {GeoPoint? point}) =>
      apiCall(() async {
        await _dio.put<dynamic>(
          '/machines/$machineId',
          data: {
            'name': name,
            'locationName': location.isEmpty ? null : location,
            // Sin punto no se mandan: el API conserva el que tenga.
            'latitude': ?point?.latitude,
            'longitude': ?point?.longitude,
          },
        );
      });

  @override
  Future<void> setMachineActive(int machineId, bool active) => apiCall(() async {
    await _dio.post<dynamic>('/machines/$machineId/${active ? 'activate' : 'deactivate'}');
  });

  @override
  Future<MachineKeyResponseDto> rotateKey(int machineId) => apiCall(() async {
    final response = await _dio.post<dynamic>('/machines/$machineId/rotate-key');
    return MachineKeyResponseDto.fromJson(response.data as Map<String, dynamic>);
  });

  @override
  Future<List<MachineEventResponseDto>> getEvents(int machineId) => apiCall(() async {
    final response = await _dio.get<dynamic>('/machines/$machineId/events');
    return (response.data as List)
        .map((json) => MachineEventResponseDto.fromJson(json as Map<String, dynamic>))
        .toList();
  });
}
