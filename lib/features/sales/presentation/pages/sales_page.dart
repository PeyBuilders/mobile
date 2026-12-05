import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/viewmodels/load_status.dart';
import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../../../core/shared/widgets/app_error_view.dart';
import '../../../../core/shared/widgets/app_loading_view.dart';
import '../../../../core/shared/widgets/app_stale_banner.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../components/sale_card.dart';
import '../viewmodels/sales_view_model.dart';

/// Pestaña Ventas: todas las ventas de hoy.
class SalesPage extends StatelessWidget {
  const SalesPage({super.key, required this.onOpenSale});

  final void Function(int saleId) onOpenSale;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SalesViewModel>();

    if (vm.data == null) {
      return vm.status == LoadStatus.error
          ? AppErrorView(message: vm.errorMessage ?? 'Sin conexión', onRetry: vm.refresh)
          : const AppLoadingView(label: 'Cargando ventas');
    }

    final sales = vm.sales;
    final collected = sales.where((s) => s.isCollected).fold<double>(0, (sum, s) => sum + s.amount);
    final text = Theme.of(context).textTheme;
    final header = <Widget>[
      if (vm.isStale)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: AppStaleBanner(lastUpdated: vm.lastUpdated),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Text(
          '${sales.length == 1 ? '1 venta registrada' : '${sales.length} ventas registradas'}'
          ' · ${Formatters.money(collected)} cobrados',
          style: text.bodyMedium?.copyWith(
            color: AppColors.inkMuted,
            fontFeatures: AppTheme.tabularFigures,
          ),
        ),
      ),
    ];

    return RefreshIndicator(
      onRefresh: vm.refresh,
      child: sales.isEmpty
          ? ListView(
              children: [
                ...header,
                const AppEmptyView(
                  icon: Icons.receipt_long_outlined,
                  message: 'Aún no hay ventas hoy',
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: sales.length + 1,
              separatorBuilder: (_, index) =>
                  index == 0 ? const SizedBox.shrink() : const Divider(indent: 16, endIndent: 16),
              itemBuilder: (_, index) {
                if (index == 0) {
                  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: header);
                }
                final sale = sales[index - 1];
                return SaleCard(
                  key: ValueKey(sale.id),
                  sale: sale,
                  onTap: () => onOpenSale(sale.id),
                );
              },
            ),
    );
  }
}
