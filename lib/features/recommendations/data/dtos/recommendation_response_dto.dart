import '../../../../core/utils/money.dart';
import '../../domain/entities/recommendation_entity.dart';

class RecommendationResponseDto {
  const RecommendationResponseDto(this._entity);

  factory RecommendationResponseDto.fromJson(Map<String, dynamic> json) =>
      RecommendationResponseDto(
        RecommendationEntity(
          laneNumber: json['laneNumber'] as int,
          productName: json['productName'] as String,
          price: Money.fromJson(json['price']),
          message: json['message'] as String,
          fromAi: json['source'] == 'AI',
        ),
      );

  final RecommendationEntity _entity;

  RecommendationEntity toEntity() => _entity;
}
