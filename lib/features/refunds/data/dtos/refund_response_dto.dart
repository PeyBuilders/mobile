import '../../../../core/utils/json_reader.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/refund_entity.dart';
import '../../domain/entities/refund_status.dart';

class RefundResponseDto {
  const RefundResponseDto(this._entity);

  factory RefundResponseDto.fromJson(Map<String, dynamic> json) => RefundResponseDto(
    RefundEntity(
      paymentId: json['paymentId'] as int,
      saleId: json['saleId'] as int,
      laneNumber: json['laneNumber'] as int,
      outcome: json['outcome'] as String,
      amount: Money.fromJson(json['amount']),
      status: RefundStatus.values.byName((json['status'] as String).toLowerCase()),
      trackingKey: json['trackingKey'] as String?,
      paidAt: JsonReader.toDateOrNull(json['paidAt']),
      refundedAt: JsonReader.toDateOrNull(json['refundedAt']),
      reference: json['refundReference'] as String?,
    ),
  );

  final RefundEntity _entity;

  RefundEntity toEntity() => _entity;
}
