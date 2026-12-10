import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../../../../core/utils/money.dart';
import 'lane_remote_datasource.dart';

class LaneRemoteDatasourceImpl implements LaneRemoteDatasource {
  LaneRemoteDatasourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<void> createLane(int machineId, int laneNumber, int capacity, int lowStockThreshold) =>
      apiCall(() async {
        await _dio.post<dynamic>(
          '/machines/$machineId/lanes',
          data: {
            'laneNumber': laneNumber,
            'capacity': capacity,
            'lowStockThreshold': lowStockThreshold,
          },
        );
      });

  @override
  Future<void> updateLane(int machineId, int laneId, int capacity, int lowStockThreshold) =>
      apiCall(() async {
        await _dio.put<dynamic>(
          '/machines/$machineId/lanes/$laneId',
          data: {'capacity': capacity, 'lowStockThreshold': lowStockThreshold},
        );
      });

  @override
  Future<void> assignProduct(int machineId, int laneId, int productId, Money price) =>
      apiCall(() async {
        await _dio.put<dynamic>(
          '/machines/$machineId/lanes/$laneId/product',
          data: {'productId': productId, 'price': price.toJson()},
        );
      });

  @override
  Future<void> clearProduct(int machineId, int laneId) => apiCall(() async {
    await _dio.delete<dynamic>('/machines/$machineId/lanes/$laneId/product');
  });

  @override
  Future<void> setLaneEnabled(int machineId, int laneId, bool enabled) => apiCall(() async {
    await _dio.post<dynamic>(
      '/machines/$machineId/lanes/$laneId/${enabled ? 'enable' : 'disable'}',
    );
  });

  @override
  Future<void> deleteLane(int machineId, int laneId) => apiCall(() async {
    await _dio.delete<dynamic>('/machines/$machineId/lanes/$laneId');
  });
}
