import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../../domain/entities/refund_status.dart';
import '../dtos/refund_response_dto.dart';
import 'refund_remote_datasource.dart';

class RefundRemoteDatasourceImpl implements RefundRemoteDatasource {
  RefundRemoteDatasourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<RefundResponseDto>> getRefunds(RefundStatus status) => apiCall(() async {
    final response = await _dio.get<dynamic>(
      '/refunds',
      queryParameters: {'status': status.name.toUpperCase()},
    );
    return (response.data as List)
        .map((json) => RefundResponseDto.fromJson(json as Map<String, dynamic>))
        .toList();
  });

  @override
  Future<void> registerRefund(int paymentId, String reference) => apiCall(() async {
    await _dio.post<dynamic>('/refunds/$paymentId', data: {'reference': reference});
  });
}
