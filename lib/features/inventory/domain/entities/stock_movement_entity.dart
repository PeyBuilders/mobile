import 'movement_type.dart';

class StockMovementEntity {
  const StockMovementEntity({
    required this.id,
    required this.type,
    required this.quantityDelta,
    this.reason,
    required this.createdAt,
  });

  final int id;
  final MovementType type;
  final int quantityDelta;
  final String? reason;
  final DateTime createdAt;
}
