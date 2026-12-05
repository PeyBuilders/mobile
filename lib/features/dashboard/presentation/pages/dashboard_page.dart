import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/viewmodels/load_status.dart';
import '../../../../core/shared/widgets/app_error_view.dart';
import '../../../../core/shared/widgets/app_loading_view.dart';
import '../../../../core/shared/widgets/app_stale_banner.dart';
import '../../domain/entities/alert_entity.dart';
import '../../domain/entities/alert_type.dart';
import '../components/alert_card.dart';
import '../components/machine_status_card.dart';
import '../components/recent_sales_card.dart';
import '../components/revenue_card.dart';
import '../viewmodels/dashboard_view_model.dart';

/// Pestaña Hoy: alertas, ingresos, estado de la máquina y últimas ventas.
class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.onOpenSale,
    required this.onOpenSales,
    required this.onOpenInventory,
  });

  final void Function(int saleId) onOpenSale;
  final VoidCallback onOpenSales;
  final VoidCallback onOpenInventory;

  static const List<AlertType> _priority = [
    AlertType.paidNotDelivered,
    AlertType.machineOffline,
    AlertType.outOfStock,
    AlertType.lowStock,
    AlertType.unknown,
  ];

  VoidCallback? _onTapAlert(AlertEntity alert) => switch (alert.type) {
        AlertType.paidNotDelivered when alert.saleId != null => () => onOpenSale(alert.saleId!),
        AlertType.lowStock || AlertType.outOfStock => onOpenInventory,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DashboardViewModel>();
    final summary = vm.summary;

    if (summary == null) {
      return vm.status == LoadStatus.error
          ? AppErrorView(message: vm.errorMessage ?? 'Sin conexión', onRetry: vm.refresh)
          : const AppLoadingView(label: 'Cargando el resumen de hoy');
    }

    final alerts = [...summary.alerts]
      ..sort((a, b) => _priority.indexOf(a.type).compareTo(_priority.indexOf(b.type)));

    return RefreshIndicator(
      onRefresh: vm.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (vm.isStale) ...[
            AppStaleBanner(lastUpdated: vm.lastUpdated),
            const SizedBox(height: 12),
          ],
          for (final alert in alerts) ...[
            AlertCard(alert: alert, onTap: _onTapAlert(alert)),
            const SizedBox(height: 8),
          ],
          if (alerts.isNotEmpty) const SizedBox(height: 8),
          RevenueCard(summary: summary),
          const SizedBox(height: 12),
          MachineStatusCard(machine: summary.machine),
          const SizedBox(height: 12),
          RecentSalesCard(
            sales: summary.recentSales,
            onOpenSale: onOpenSale,
            onOpenSales: onOpenSales,
          ),
        ],
      ),
    );
  }
}
