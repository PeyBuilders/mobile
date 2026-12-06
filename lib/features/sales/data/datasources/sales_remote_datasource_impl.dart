import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

import '../../../../core/errors/failures.dart';
import '../dtos/sale_response_dto.dart';
import 'sales_remote_datasource.dart';

class SalesRemoteDatasourceImpl implements SalesRemoteDatasource {
  final Dio _dio;
  SalesRemoteDatasourceImpl(this._dio);

  @override
  Future<List<SaleResponseDto>> getSales(DateTime date) async {
    try {
      final response = await _dio.get<dynamic>(
        '/sales',
        queryParameters: {'date': DateFormat('yyyy-MM-dd').format(date)},
      );
      return (response.data as List)
          .map((e) => SaleResponseDto.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ServerFailure(_message(e, 'No se pudieron cargar las ventas'));
    }
  }

  @override
  Future<SaleResponseDto> getSale(int id) async {
    try {
      final response = await _dio.get<dynamic>('/sales/$id');
      return SaleResponseDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerFailure(_message(e, 'No se pudo cargar la venta'));
    }
  }

  @override
  Future<SaleResponseDto> resolveSale(int id) async {
    try {
      final response = await _dio.post<dynamic>('/sales/$id/resolve');
      return SaleResponseDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ServerFailure(_message(e, 'No se pudo marcar como atendida'));
    }
  }

  String _message(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map && data['message'] is String) return data['message'] as String;
    return fallback;
  }
}
