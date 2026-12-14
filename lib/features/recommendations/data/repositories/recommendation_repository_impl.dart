import '../../domain/entities/recommendation_entity.dart';
import '../../domain/repositories/recommendation_repository.dart';
import '../datasources/recommendation_remote_datasource.dart';
import '../dtos/recommendation_request_dto.dart';

class RecommendationRepositoryImpl implements RecommendationRepository {
  RecommendationRepositoryImpl(this._datasource);

  final RecommendationRemoteDatasource _datasource;

  @override
  Future<RecommendationEntity> recommend(int machineId, String question) async =>
      (await _datasource.recommend(
        machineId,
        RecommendationRequestDto(question: question),
      )).toEntity();
}
