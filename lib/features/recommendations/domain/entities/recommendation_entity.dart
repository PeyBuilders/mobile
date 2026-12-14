import '../../../../core/utils/money.dart';

class RecommendationEntity {
  const RecommendationEntity({
    required this.laneNumber,
    required this.productName,
    required this.price,
    required this.message,
    required this.fromAi,
  });

  final int laneNumber;
  final String productName;
  final Money price;
  final String message;

  /// `false` cuando la IA no respondió y se eligió por ventas.
  final bool fromAi;
}
