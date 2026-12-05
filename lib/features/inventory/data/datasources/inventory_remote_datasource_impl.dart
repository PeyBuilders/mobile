import 'package:dio/dio.dart';

import '../../../../core/errors/failures.dart';
import '../dtos/lane_response_dto.dart';
import '../dtos/restock_request_dto.dart';
import '../dtos/update_lane_request_dto.dart';
import 'inventory_remote_datasource.dart';

class InventoryRemoteDatasourceImpl implements InventoryRemoteDatasource {
  final Dio _dio;
  InventoryRemoteDatasourceImpl(this._dio);

  @override
  Future<List<LaneResponseDto>> getLanes() async {
    try {
      final response = await _dio.get<dynamic>('/lanes');
      return (response.data as List)
          .map((e) => LaneResponseDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerFailure(_message(e, 'No se pudo cargar el inventario'));
    }
  }

  @override
  Future<LaneResponseDto> restock(int laneId, RestockRequestDto request) async {
    try {
      final response = await _dio.patch<dynamic>('/lanes/$laneId/stock', data: request.toJson());
      return LaneResponseDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerFailure(_message(e, 'No se pudo guardar la recarga'));
    }
  }

  @override
  Future<LaneResponseDto> updateLane(int laneId, UpdateLaneRequestDto request) async {
    try {
      final response = await _dio.patch<dynamic>('/lanes/$laneId', data: request.toJson());
      return LaneResponseDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerFailure(_message(e, 'No se pudo guardar el carril'));
    }
  }

  String _message(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) return data['message'] as String;
    return fallback;
  }
}
