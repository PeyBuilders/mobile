import '../../../../core/utils/json_reader.dart';
import '../../domain/entities/movement_type.dart';
import '../../domain/entities/stock_movement_entity.dart';

class StockMovementResponseDto {
  const StockMovementResponseDto(this._entity);

  factory StockMovementResponseDto.fromJson(Map<String, dynamic> json) => StockMovementResponseDto(
    StockMovementEntity(
      id: json['id'] as int,
      type: MovementType.values.byName((json['type'] as String).toLowerCase()),
      quantityDelta: json['quantityDelta'] as int,
      reason: json['reason'] as String?,
      createdAt: JsonReader.toDate(json['createdAt']),
    ),
  );

  final StockMovementEntity _entity;

  StockMovementEntity toEntity() => _entity;
}
