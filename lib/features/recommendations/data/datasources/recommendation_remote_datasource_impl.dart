import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../dtos/recommendation_request_dto.dart';
import '../dtos/recommendation_response_dto.dart';
import 'recommendation_remote_datasource.dart';

class RecommendationRemoteDatasourceImpl implements RecommendationRemoteDatasource {
  RecommendationRemoteDatasourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<RecommendationResponseDto> recommend(int machineId, RecommendationRequestDto request) =>
      apiCall(() async {
        final response = await _dio.post<dynamic>(
          '/machines/$machineId/recommendations',
          data: request.toJson(),
        );
        return RecommendationResponseDto.fromJson(response.data as Map<String, dynamic>);
      });
}
