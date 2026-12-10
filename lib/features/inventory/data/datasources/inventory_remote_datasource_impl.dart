import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../../domain/entities/movement_type.dart';
import '../dtos/lane_stock_response_dto.dart';
import '../dtos/stock_movement_response_dto.dart';
import 'inventory_remote_datasource.dart';

class InventoryRemoteDatasourceImpl implements InventoryRemoteDatasource {
  InventoryRemoteDatasourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<LaneStockResponseDto>> getStock(int machineId) => apiCall(() async {
    final response = await _dio.get<dynamic>('/dashboard/machines/$machineId/stock');
    return (response.data as List)
        .map((json) => LaneStockResponseDto.fromJson(json as Map<String, dynamic>))
        .toList();
  });

  @override
  Future<void> recordMovement(
    int machineId,
    int laneId,
    MovementType type,
    int quantity,
    String reason,
  ) => apiCall(() async {
    await _dio.post<dynamic>(
      '/machines/$machineId/lanes/$laneId/movements',
      data: {
        'type': type.name.toUpperCase(),
        'quantity': quantity,
        'reason': reason.isEmpty ? null : reason,
      },
    );
  });

  @override
  Future<List<StockMovementResponseDto>> getMovements(int machineId, int laneId) =>
      apiCall(() async {
        final response = await _dio.get<dynamic>('/machines/$machineId/lanes/$laneId/movements');
        return (response.data as List)
            .map((json) => StockMovementResponseDto.fromJson(json as Map<String, dynamic>))
            .toList();
      });
}
