import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/daily_sales_entity.dart';

/// Las cifras del día en columnas separadas por líneas finas.
class DayStats extends StatelessWidget {
  const DayStats({super.key, required this.today});

  final DailySalesEntity today;

  @override
  Widget build(BuildContext context) {
    final stats = <(String, String, Color)>[
      ('Intentos', '${today.attempts}', AppColors.ink),
      ('Pagadas', '${today.paidCount}', AppColors.ink),
      ('Entregadas', '${today.deliveredCount}', AppColors.success),
      (
        'Fallidas',
        '${today.deliveryFailedCount}',
        today.deliveryFailedCount > 0 ? AppColors.danger : AppColors.ink,
      ),
      ('Vencidas', '${today.expiredCount}', AppColors.ink),
      if (today.paidAfterExpiryCount > 0)
        ('Pagos tardíos', '${today.paidAfterExpiryCount}', AppColors.warning),
      if (today.pendingRefundCount > 0)
        ('Por devolver', Formatters.money(today.pendingRefundAmount), AppColors.warning),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        // Menos columnas si la pantalla es angosta o la letra es grande.
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final columns = (constraints.maxWidth / (110 * scale)).floor().clamp(1, 3);
        final width = constraints.maxWidth / columns;
        return Wrap(
          children: [
            for (final (index, (label, value, color)) in stats.indexed)
              Container(
                width: width,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border(
                    top: const BorderSide(color: AppColors.border),
                    left: index % columns == 0
                        ? BorderSide.none
                        : const BorderSide(color: AppColors.border),
                  ),
                ),
                child: MergeSemantics(
                  child: Column(
                    children: [
                      Text(
                        value,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w600,
                          fontFeatures: AppTheme.tabularFigures,
                        ),
                      ),
                      Text(
                        label,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.inkMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
