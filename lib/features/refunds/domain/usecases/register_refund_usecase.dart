import '../repositories/refund_repository.dart';

class RegisterRefundUseCase {
  RegisterRefundUseCase(this._repository);

  final RefundRepository _repository;

  Future<void> call(int paymentId, String reference) =>
      _repository.registerRefund(paymentId, reference);
}
