import '../../../../core/utils/money.dart';
import '../../domain/entities/daily_sales_entity.dart';

class DailySalesResponseDto {
  const DailySalesResponseDto(this._entity);

  /// Día sin ventas: el API no manda renglón.
  static const DailySalesResponseDto empty = DailySalesResponseDto(DailySalesEntity());

  factory DailySalesResponseDto.fromJson(Map<String, dynamic> json) => DailySalesResponseDto(
    DailySalesEntity(
      attempts: json['attempts'] as int,
      paidCount: json['paidCount'] as int,
      deliveredCount: json['deliveredCount'] as int,
      deliveryFailedCount: json['deliveryFailedCount'] as int,
      expiredCount: json['expiredCount'] as int,
      paidAfterExpiryCount: json['paidAfterExpiryCount'] as int,
      pendingRefundCount: json['pendingRefundCount'] as int,
      revenue: Money.fromJson(json['revenue']),
      pendingRefundAmount: Money.fromJson(json['pendingRefundAmount']),
    ),
  );

  final DailySalesEntity _entity;

  DailySalesEntity toEntity() => _entity;
}
