import '../../domain/entities/alert_entity.dart';
import '../../domain/entities/alert_type.dart';

class AlertResponseDto {
  final String type;
  final String message;
  final int? laneId;
  final int? saleId;

  const AlertResponseDto({required this.type, required this.message, this.laneId, this.saleId});

  factory AlertResponseDto.fromJson(Map<String, dynamic> json) => AlertResponseDto(
        type: json['type'] as String,
        message: json['message'] as String? ?? '',
        laneId: json['laneId'] as int?,
        saleId: json['saleId'] as int?,
      );

  static const Map<String, AlertType> _types = {
    'LOW_STOCK': AlertType.lowStock,
    'OUT_OF_STOCK': AlertType.outOfStock,
    'MACHINE_OFFLINE': AlertType.machineOffline,
    'PAID_NOT_DELIVERED': AlertType.paidNotDelivered,
  };

  AlertEntity toEntity() => AlertEntity(
        type: _types[type] ?? AlertType.unknown,
        message: message,
        laneId: laneId,
        saleId: saleId,
      );
}
