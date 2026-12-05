import '../../../../core/utils/json_reader.dart';
import '../../domain/entities/sale_entity.dart';
import '../../domain/entities/sale_status.dart';

class SaleResponseDto {
  final int id;
  final int laneId;
  final String productName;
  final double amount;
  final String status;
  final DateTime createdAt;
  final DateTime? paidAt;
  final DateTime? deliveredAt;
  final DateTime? resolvedAt;
  final String? codiReference;

  const SaleResponseDto({
    required this.id,
    required this.laneId,
    required this.productName,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.paidAt,
    this.deliveredAt,
    this.resolvedAt,
    this.codiReference,
  });

  factory SaleResponseDto.fromJson(Map<String, dynamic> json) => SaleResponseDto(
        id: json['id'] as int,
        laneId: json['laneId'] as int,
        productName: json['productName'] as String,
        amount: JsonReader.toDouble(json['amount']),
        status: json['status'] as String,
        createdAt: JsonReader.toLocalDate(json['createdAt']),
        paidAt: JsonReader.toLocalDateOrNull(json['paidAt']),
        deliveredAt: JsonReader.toLocalDateOrNull(json['deliveredAt']),
        resolvedAt: JsonReader.toLocalDateOrNull(json['resolvedAt']),
        codiReference: json['codiReference'] as String?,
      );

  static const Map<String, SaleStatus> _statuses = {
    'CREATED': SaleStatus.created,
    'QR_SHOWN': SaleStatus.qrShown,
    'PAID': SaleStatus.paid,
    'DELIVERED': SaleStatus.delivered,
    'EXPIRED': SaleStatus.expired,
    'FAILED': SaleStatus.failed,
  };

  SaleEntity toEntity() => SaleEntity(
        id: id,
        laneId: laneId,
        productName: productName,
        amount: amount,
        status: _statuses[status] ?? SaleStatus.unknown,
        createdAt: createdAt,
        paidAt: paidAt,
        deliveredAt: deliveredAt,
        resolvedAt: resolvedAt,
        codiReference: codiReference,
      );
}
