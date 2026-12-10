import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/usecases/get_daily_sales_usecase.dart';
import '../../../sales/domain/usecases/get_sales_usecase.dart';
import '../../../machines/domain/usecases/get_machine_usecase.dart';
import 'dashboard_snapshot.dart';

class DashboardViewModel extends PollingViewModel<DashboardSnapshot> {
  DashboardViewModel({
    required this.machineId,
    required this.isOwner,
    required GetDailySalesUseCase getDailySales,
    required GetSalesUseCase getSales,
    required GetMachineUseCase getMachine,
    DateTime Function()? now,
    super.interval,
  }) : _getDailySales = getDailySales,
       _getSales = getSales,
       _getMachine = getMachine,
       _now = now ?? DateTime.now;

  final int machineId;
  final bool isOwner;
  final GetDailySalesUseCase _getDailySales;
  final GetSalesUseCase _getSales;
  final GetMachineUseCase _getMachine;
  final DateTime Function() _now;

  /// Dinero cobrado sin entregar, devoluciones o máquina desconectada.
  bool get hasUrgentAlerts {
    final snapshot = data;
    if (snapshot == null) return false;
    return snapshot.today.deliveryFailedCount > 0 ||
        snapshot.today.pendingRefundCount > 0 ||
        snapshot.machine?.online == false;
  }

  @override
  Future<DashboardSnapshot> fetch() async {
    final daily = _getDailySales(machineId, Formatters.serverDate(_now()));
    final sales = _getSales(machineId, limit: 5);
    final machine = isOwner ? _getMachine(machineId) : Future.value(null);
    await Future.wait<Object?>([daily, sales, machine]);
    return DashboardSnapshot(today: await daily, recentSales: await sales, machine: await machine);
  }

  @override
  void didLoad(DashboardSnapshot? previous, DashboardSnapshot current) {
    final failed = current.today.deliveryFailedCount;
    if (failed > (previous?.today.deliveryFailedCount ?? 0)) {
      announce('Alerta: $failed pagadas sin entregar');
    }
    final online = current.machine?.online;
    final wasOnline = previous?.machine?.online;
    if (online != null && wasOnline != null && online != wasOnline) {
      announce(online ? 'Máquina en línea' : 'Máquina desconectada');
    }
  }
}
