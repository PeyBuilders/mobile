import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../domain/entities/sale_entity.dart';
import '../../domain/usecases/get_sales_usecase.dart';

class SalesViewModel extends PollingViewModel<List<SaleEntity>> {
  SalesViewModel({
    required GetSalesUseCase getSales,
    DateTime Function()? today,
    super.interval,
    super.clock,
  })  : _getSales = getSales,
        _today = today ?? DateTime.now;

  final GetSalesUseCase _getSales;
  final DateTime Function() _today;

  /// Ventas de hoy, de la más reciente a la más antigua.
  List<SaleEntity> get sales => data ?? const [];

  @override
  Future<List<SaleEntity>> fetch() async {
    final sales = await _getSales(_today());
    return [...sales]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}
