import '../../../../core/utils/money.dart';

/// Resumen de un día. [revenue] lo calcula el API: no se recalcula aquí.
class DailySalesEntity {
  const DailySalesEntity({
    this.attempts = 0,
    this.paidCount = 0,
    this.revenue = Money.zero,
    this.deliveredCount = 0,
    this.deliveryFailedCount = 0,
    this.expiredCount = 0,
    this.paidAfterExpiryCount = 0,
    this.pendingRefundCount = 0,
    this.pendingRefundAmount = Money.zero,
  });

  final int attempts;
  final int paidCount;
  final int deliveredCount;
  final int deliveryFailedCount;
  final int expiredCount;
  final int paidAfterExpiryCount;
  final int pendingRefundCount;
  final Money revenue;
  final Money pendingRefundAmount;
}
