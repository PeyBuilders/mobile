import 'package:material_ui/material_ui.dart';

import '../../../../core/shared/widgets/app_divided.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/shared/widgets/app_info_row.dart';
import '../../domain/entities/sale_entity.dart';
import '../components/sale_status_chip.dart';

class SaleDetailPage extends StatelessWidget {
  const SaleDetailPage({super.key, required this.sale});

  final SaleEntity sale;

  @override
  Widget build(BuildContext context) {
    String when(DateTime? date) => date == null ? '—' : Formatters.dateTime(date);
    return Scaffold(
      appBar: AppBar(title: Text('Venta ${sale.id}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppDivided(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(sale.productName, style: Theme.of(context).textTheme.titleMedium),
                Text(
                  Formatters.money(sale.amount),
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
                const SizedBox(height: 8),
                SaleStatusChip(status: sale.status),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppInfoRow(label: 'Carril', value: '${sale.laneNumber}'),
          AppInfoRow(label: 'Monto', value: Formatters.money(sale.amount)),
          AppInfoRow(label: 'Creada', value: when(sale.createdAt)),
          AppInfoRow(label: 'Pagada', value: when(sale.paidAt)),
          AppInfoRow(label: 'Entregada', value: when(sale.deliveredAt)),
          if (sale.transactionId != null)
            AppInfoRow(label: 'Transacción CoDi', value: sale.transactionId!),
          if (sale.refundedAt != null) AppInfoRow(label: 'Devuelta', value: when(sale.refundedAt)),
          if (sale.pendingRefundCount > 0)
            AppInfoRow(label: 'Pagos por devolver', value: '${sale.pendingRefundCount}'),
        ],
      ),
    );
  }
}
