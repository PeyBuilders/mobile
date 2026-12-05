import 'package:dio/dio.dart';

import '../../../../core/errors/failures.dart';
import '../dtos/dashboard_summary_response_dto.dart';
import 'dashboard_remote_datasource.dart';

class DashboardRemoteDatasourceImpl implements DashboardRemoteDatasource {
  final Dio _dio;
  DashboardRemoteDatasourceImpl(this._dio);

  @override
  Future<DashboardSummaryResponseDto> getTodaySummary() async {
    try {
      final response = await _dio.get<dynamic>('/dashboard/today');
      return DashboardSummaryResponseDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      final data = e.response?.data;
      throw ServerFailure(
        data is Map && data['message'] is String
            ? data['message'] as String
            : 'No se pudo cargar el resumen',
      );
    }
  }
}
