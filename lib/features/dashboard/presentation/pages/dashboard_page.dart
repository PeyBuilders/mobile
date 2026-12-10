import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../sales/domain/entities/sale_entity.dart';
import '../components/alert_row.dart';
import '../components/day_stats.dart';
import '../components/machine_status.dart';
import '../components/map_sheet_layout.dart';
import '../../../sales/presentation/components/sale_card.dart';
import '../components/revenue_summary.dart';
import '../viewmodels/dashboard_snapshot.dart';
import '../viewmodels/dashboard_view_model.dart';

/// Pestaña Hoy: el mapa de fondo y, en un panel, alertas, estado, ventas del día
/// y últimas ventas.
class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.onOpenSale,
    required this.onOpenSales,
    this.onOpenRefunds,
    required this.map,
  });

  final void Function(SaleEntity sale) onOpenSale;
  final VoidCallback onOpenSales;

  /// Fondo de la pantalla (el mapa de máquinas); recibe lo que el panel tapa.
  final Widget Function(EdgeInsets covered) map;

  /// `null` en modo solo lectura.
  final VoidCallback? onOpenRefunds;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    return MapSheetLayout(
      map: map,
      panel: (controller, handle) => AppAsyncBody<DashboardSnapshot>(
        viewModel: vm,
        controller: controller,
        header: handle,
        loadingLabel: 'Cargando el resumen de hoy',
        builder: (snapshot) {
          final today = snapshot.today;
          final machine = snapshot.machine;
          return [
            RevenueSummary(
              amount: Formatters.money(today.revenue),
              status: !vm.isOwner
                  ? const MachineStatus(label: 'Solo lectura', color: AppColors.inkMuted)
                  : machine == null
                  ? null
                  : machine.online
                  ? const MachineStatus(label: 'Máquina en línea', color: AppColors.success)
                  : MachineStatus(
                      label: machine.lastSeenAt == null
                          ? 'Máquina desconectada'
                          : 'Desconectada desde ${Formatters.dateTime(machine.lastSeenAt!)}',
                      color: AppColors.danger,
                    ),
            ),
            if (today.deliveryFailedCount > 0)
              AlertRow(
                icon: Icons.error_outline,
                message: 'Pagadas sin entregar hoy: ${today.deliveryFailedCount}',
                onTap: onOpenSales,
              ),
            if (today.pendingRefundCount > 0)
              AlertRow(
                icon: Icons.currency_exchange,
                message: 'Devoluciones pendientes: ${today.pendingRefundCount}',
                onTap: onOpenRefunds,
              ),
            const SizedBox(height: 8),
            DayStats(today: today),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text('Últimas ventas', style: Theme.of(context).textTheme.titleMedium),
                ),
                TextButton(onPressed: onOpenSales, child: const Text('Ver todas')),
              ],
            ),
            if (snapshot.recentSales.isEmpty)
              const AppEmptyView(icon: Icons.receipt_long_outlined, message: 'Aún no hay ventas'),
            for (final sale in snapshot.recentSales)
              SaleCard(key: ValueKey(sale.id), sale: sale, onTap: () => onOpenSale(sale)),
          ];
        },
      ),
    );
  }
}
