import '../../domain/entities/refund_entity.dart';
import '../../domain/entities/refund_status.dart';
import '../../domain/repositories/refund_repository.dart';
import '../datasources/refund_remote_datasource.dart';

class RefundRepositoryImpl implements RefundRepository {
  RefundRepositoryImpl(this._datasource);

  final RefundRemoteDatasource _datasource;

  @override
  Future<List<RefundEntity>> getRefunds(RefundStatus status) async =>
      (await _datasource.getRefunds(status)).map((dto) => dto.toEntity()).toList();

  @override
  Future<void> registerRefund(int paymentId, String reference) =>
      _datasource.registerRefund(paymentId, reference);
}
