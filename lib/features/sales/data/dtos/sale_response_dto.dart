import '../../../../core/utils/json_reader.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/sale_entity.dart';
import '../../domain/entities/sale_status.dart';

class SaleResponseDto {
  const SaleResponseDto(this._entity);

  factory SaleResponseDto.fromJson(Map<String, dynamic> json) => SaleResponseDto(
    SaleEntity(
      id: json['saleId'] as int,
      laneNumber: json['laneNumber'] as int,
      productName: json['productName'] as String,
      amount: Money.fromJson(json['amount']),
      status: _status(json['status'] as String),
      createdAt: JsonReader.toDate(json['createdAt']),
      paidAt: JsonReader.toDateOrNull(json['paidAt']),
      closedAt: JsonReader.toDateOrNull(json['closedAt']),
      transactionId: json['transactionId'] as String?,
      refundedAt: JsonReader.toDateOrNull(json['refundedAt']),
      pendingRefundCount: json['pendingRefundCount'] as int? ?? 0,
    ),
  );

  static SaleStatus _status(String value) => switch (value) {
    'CREATED' => SaleStatus.created,
    'QR_SHOWN' => SaleStatus.qrShown,
    'PAID' => SaleStatus.paid,
    'DELIVERED' => SaleStatus.delivered,
    'DELIVERY_FAILED' => SaleStatus.deliveryFailed,
    'EXPIRED' => SaleStatus.expired,
    'PAID_AFTER_EXPIRY' => SaleStatus.paidAfterExpiry,
    'CANCELLED' => SaleStatus.cancelled,
    _ => SaleStatus.unknown,
  };

  final SaleEntity _entity;

  SaleEntity toEntity() => _entity;
}
