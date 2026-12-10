import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../dtos/daily_sales_response_dto.dart';
import 'dashboard_remote_datasource.dart';

class DashboardRemoteDatasourceImpl implements DashboardRemoteDatasource {
  DashboardRemoteDatasourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<DailySalesResponseDto> getDailySales(int machineId, String date) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/dashboard/machines/$machineId/daily-sales',
      queryParameters: {'from': date, 'to': date},
    );
    final days = response.data as List;
    return days.isEmpty
        ? DailySalesResponseDto.empty
        : DailySalesResponseDto.fromJson(days.first as Map<String, dynamic>);
  });
}
