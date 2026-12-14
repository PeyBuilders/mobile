import '../entities/recommendation_entity.dart';
import '../repositories/recommendation_repository.dart';

class GetRecommendationUseCase {
  GetRecommendationUseCase(this._repository);

  final RecommendationRepository _repository;

  Future<RecommendationEntity> call(int machineId, String question) =>
      _repository.recommend(machineId, question);
}
