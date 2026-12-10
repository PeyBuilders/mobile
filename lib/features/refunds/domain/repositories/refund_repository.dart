import '../entities/refund_entity.dart';
import '../entities/refund_status.dart';

abstract class RefundRepository {
  Future<List<RefundEntity>> getRefunds(RefundStatus status);
  Future<void> registerRefund(int paymentId, String reference);
}
