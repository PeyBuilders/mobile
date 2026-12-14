import '../dtos/recommendation_request_dto.dart';
import '../dtos/recommendation_response_dto.dart';

abstract class RecommendationRemoteDatasource {
  Future<RecommendationResponseDto> recommend(int machineId, RecommendationRequestDto request);
}
