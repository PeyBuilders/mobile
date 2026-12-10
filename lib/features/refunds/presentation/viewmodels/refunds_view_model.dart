import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../domain/entities/refund_entity.dart';
import '../../domain/entities/refund_status.dart';
import '../../domain/usecases/get_refunds_usecase.dart';
import '../../domain/usecases/register_refund_usecase.dart';

class RefundsViewModel extends PollingViewModel<List<RefundEntity>> {
  RefundsViewModel({
    required GetRefundsUseCase getRefunds,
    required RegisterRefundUseCase registerRefund,
  }) : _getRefunds = getRefunds,
       _registerRefund = registerRefund;

  final GetRefundsUseCase _getRefunds;
  final RegisterRefundUseCase _registerRefund;
  RefundStatus _filter = RefundStatus.pending;

  RefundStatus get filter => _filter;

  /// Solo lo del filtro actual: una respuesta anterior puede llegar tarde.
  List<RefundEntity> get refunds =>
      (data ?? const <RefundEntity>[]).where((r) => r.status == _filter).toList();

  Future<void> setFilter(RefundStatus filter) {
    _filter = filter;
    notifyListeners();
    return refresh();
  }

  @override
  Future<List<RefundEntity>> fetch() => _getRefunds(_filter);

  Future<bool> register(int paymentId, String reference) =>
      submit(() => _registerRefund(paymentId, reference));
}
