import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../dtos/sale_response_dto.dart';
import 'sales_remote_datasource.dart';

class SalesRemoteDatasourceImpl implements SalesRemoteDatasource {
  SalesRemoteDatasourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<SaleResponseDto>> getSales(int machineId, {int limit = 200}) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/dashboard/machines/$machineId/sales',
      queryParameters: {'limit': limit},
    );
    return (response.data as List)
        .map((json) => SaleResponseDto.fromJson(json as Map<String, dynamic>))
        .toList();
  });
}
