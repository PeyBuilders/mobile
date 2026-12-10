import '../../domain/entities/refund_status.dart';
import '../dtos/refund_response_dto.dart';

abstract class RefundRemoteDatasource {
  Future<List<RefundResponseDto>> getRefunds(RefundStatus status);
  Future<void> registerRefund(int paymentId, String reference);
}
