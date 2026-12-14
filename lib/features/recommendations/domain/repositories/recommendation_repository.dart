import '../entities/recommendation_entity.dart';

abstract class RecommendationRepository {
  Future<RecommendationEntity> recommend(int machineId, String question);
}
