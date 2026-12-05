import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/dashboard_summary_entity.dart';

class RevenueCard extends StatelessWidget {
  const RevenueCard({super.key, required this.summary});

  final DashboardSummaryEntity summary;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final delta = summary.revenue - summary.yesterdayRevenue;
    final up = delta > 0;
    final same = delta == 0;
    final deltaColor = same
        ? AppColors.inkMuted
        : up
        ? AppColors.success
        : AppColors.danger;
    final deltaText = same
        ? 'Igual que ayer'
        : '${up ? '+' : '−'}${Formatters.money(delta.abs())} vs ayer';
    final deltaLabel = same
        ? 'Igual que ayer'
        : '${up ? 'Sube' : 'Baja'} ${Formatters.money(delta.abs())} respecto a ayer';
    final sales = summary.salesCount == 1 ? '1 venta' : '${summary.salesCount} ventas';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Ingresos de hoy', style: text.labelLarge?.copyWith(color: AppColors.inkMuted)),
            const SizedBox(height: 4),
            Text(
              Formatters.money(summary.revenue),
              style: text.displaySmall?.copyWith(
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
                fontFeatures: AppTheme.tabularFigures,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$sales · ayer ${summary.yesterdaySalesCount}',
              style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
            ),
            const SizedBox(height: 12),
            Semantics(
              label: deltaLabel,
              excludeSemantics: true,
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      same
                          ? Icons.trending_flat
                          : up
                          ? Icons.trending_up
                          : Icons.trending_down,
                      size: 18,
                      color: deltaColor,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    deltaText,
                    style: text.bodyMedium?.copyWith(
                      color: deltaColor,
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppTheme.tabularFigures,
                    ),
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
