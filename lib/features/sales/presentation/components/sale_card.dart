import 'package:material_ui/material_ui.dart';

import '../../../../core/shared/widgets/app_divided.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/sale_entity.dart';
import 'sale_status_chip.dart';

/// Una venta en una lista.
class SaleCard extends StatelessWidget {
  const SaleCard({super.key, required this.sale, required this.onTap});

  final SaleEntity sale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (status, color, _) = SaleStatusChip.styleOf(sale.status);
    return InkWell(
      onTap: onTap,
      child: AppDivided(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(sale.productName, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(
                    'Carril ${sale.laneNumber} · ${Formatters.dateTime(sale.createdAt)}',
                    style: const TextStyle(color: AppColors.inkMuted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formatters.money(sale.amount),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
                  ),
                  Text(
                    status,
                    textAlign: TextAlign.end,
                    style: TextStyle(color: color, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
