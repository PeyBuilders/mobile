import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/sale_entity.dart';
import '../../domain/entities/sale_status.dart';
import '../../domain/usecases/get_sales_usecase.dart';

class SalesViewModel extends PollingViewModel<List<SaleEntity>> {
  SalesViewModel({required GetSalesUseCase getSales, required this.machineId, super.interval})
    : _getSales = getSales;

  final GetSalesUseCase _getSales;
  final int machineId;

  @override
  Future<List<SaleEntity>> fetch() => _getSales(machineId);

  @override
  void didLoad(List<SaleEntity>? previous, List<SaleEntity> current) {
    if (previous == null) return;
    final before = {for (final sale in previous) sale.id: sale.status};
    for (final sale in current) {
      if (sale.status == before[sale.id]) continue;
      final money = Formatters.money(sale.amount);
      if (sale.status == SaleStatus.deliveryFailed) {
        announce('Alerta: pago de $money sin entregar');
      } else if (sale.status == SaleStatus.delivered) {
        announce('Venta entregada: ${sale.productName}, $money');
      }
    }
  }
}
