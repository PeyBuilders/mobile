import '../entities/refund_entity.dart';
import '../entities/refund_status.dart';
import '../repositories/refund_repository.dart';

class GetRefundsUseCase {
  GetRefundsUseCase(this._repository);

  final RefundRepository _repository;

  Future<List<RefundEntity>> call(RefundStatus status) => _repository.getRefunds(status);
}
