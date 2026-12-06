import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/sale_entity.dart';
import '../../domain/entities/sale_status.dart';
import 'sale_status_chip.dart';

/// Renglón de una venta: producto, carril, hora, monto y estado.
class SaleCard extends StatelessWidget {
  const SaleCard({super.key, required this.sale, required this.onTap});

  final SaleEntity sale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sale.productName,
                    style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Carril ${sale.laneId} · ${Formatters.time(sale.createdAt)}',
                    style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Formatters.money(sale.amount),
                  // Lo no cobrado se atenúa: no es dinero recibido.
                  style: text.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: AppTheme.tabularFigures,
                    color: sale.isCollected ? null : AppColors.inkMuted,
                    decoration: sale.status == SaleStatus.expired
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                const SizedBox(height: 4),
                SaleStatusChip(sale: sale),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
