import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/viewmodels/load_status.dart';
import '../../../../core/shared/widgets/app_error_view.dart';
import '../../../../core/shared/widgets/app_loading_view.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/sale_entity.dart';
import '../components/sale_detail_row.dart';
import '../components/sale_status_chip.dart';
import '../viewmodels/sale_detail_view_model.dart';

class SaleDetailPage extends StatelessWidget {
  const SaleDetailPage({super.key});

  String _timeOrDash(DateTime? date) => date == null ? '—' : Formatters.time(date);

  Future<void> _resolve(BuildContext context, SaleDetailViewModel vm) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('¿Ya revisaste esta venta?'),
        content: const Text('Dejará de aparecer en las alertas.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sí, marcar atendida'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final ok = await vm.resolve();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Venta marcada como atendida' : (vm.errorMessage ?? 'No se pudo guardar'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SaleDetailViewModel>();
    final sale = vm.sale;

    return Scaffold(
      appBar: AppBar(title: Text(sale == null ? 'Venta' : 'Venta #${sale.id}')),
      body: switch (vm.status) {
        LoadStatus.error => AppErrorView(
          message: vm.errorMessage ?? 'Sin conexión',
          onRetry: vm.retry,
        ),
        LoadStatus.loaded when sale != null => _content(context, vm, sale),
        _ => const AppLoadingView(label: 'Cargando venta'),
      },
    );
  }

  Widget _content(BuildContext context, SaleDetailViewModel vm, SaleEntity sale) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        sale.productName,
                        style: text.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    SaleStatusChip(sale: sale),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  Formatters.money(sale.amount),
                  style: text.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(),
                SaleDetailRow(label: 'Carril', value: '${sale.laneId}'),
                SaleDetailRow(label: 'Creada', value: _timeOrDash(sale.createdAt)),
                SaleDetailRow(label: 'Pagada', value: _timeOrDash(sale.paidAt)),
                SaleDetailRow(label: 'Entregada', value: _timeOrDash(sale.deliveredAt)),
                if (sale.resolvedAt != null)
                  SaleDetailRow(label: 'Atendida', value: _timeOrDash(sale.resolvedAt)),
                SaleDetailRow(
                  label: 'Referencia CoDi',
                  value: sale.codiReference ?? '—',
                  copyLabel: sale.codiReference == null ? null : 'Copiar referencia',
                ),
              ],
            ),
          ),
        ),
        if (sale.needsAttention) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.dangerContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'El cliente pagó pero el producto no cayó. Revisa la máquina y, si hace falta, '
                  'devuelve el dinero. Después márcala como atendida.',
                  style: text.bodyMedium?.copyWith(color: AppColors.danger),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.danger,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: vm.isResolving ? null : () => _resolve(context, vm),
                  child: vm.isResolving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                            semanticsLabel: 'Guardando',
                          ),
                        )
                      : const Text('Marcar como atendida'),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
