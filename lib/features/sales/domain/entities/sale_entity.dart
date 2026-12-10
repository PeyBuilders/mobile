import '../../../../core/utils/money.dart';
import 'sale_status.dart';

class SaleEntity {
  const SaleEntity({
    required this.id,
    required this.laneNumber,
    required this.productName,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.paidAt,
    this.closedAt,
    this.transactionId,
    this.refundedAt,
    this.pendingRefundCount = 0,
  });

  final int id;
  final int laneNumber;
  final String productName;
  final Money amount;
  final SaleStatus status;
  final DateTime createdAt;
  final DateTime? paidAt;
  final DateTime? closedAt;
  final String? transactionId;
  final DateTime? refundedAt;
  final int pendingRefundCount;

  DateTime? get deliveredAt => status == SaleStatus.delivered ? closedAt : null;
}
