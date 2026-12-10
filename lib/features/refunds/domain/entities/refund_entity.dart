import '../../../../core/utils/money.dart';
import 'refund_status.dart';

class RefundEntity {
  const RefundEntity({
    required this.paymentId,
    required this.saleId,
    required this.laneNumber,
    required this.outcome,
    required this.amount,
    required this.status,
    this.trackingKey,
    this.paidAt,
    this.refundedAt,
    this.reference,
  });

  final int paymentId;
  final int saleId;
  final int laneNumber;

  /// `APPLIED`, `LATE`, `DUPLICATE` o `AMOUNT_MISMATCH`.
  final String outcome;
  final Money amount;
  final RefundStatus status;

  /// Clave de rastreo del pago original.
  final String? trackingKey;
  final DateTime? paidAt;
  final DateTime? refundedAt;
  final String? reference;
}
