import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// El monto del día, sin marco, con el estado de la máquina al lado.
class RevenueSummary extends StatelessWidget {
  const RevenueSummary({super.key, required this.amount, this.status});

  final String amount;
  final Widget? status;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Text('Ingresos de hoy', style: text.labelLarge?.copyWith(color: AppColors.inkMuted)),
            ?status,
          ],
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            amount,
            style: text.displayMedium?.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
              fontFeatures: AppTheme.tabularFigures,
            ),
          ),
        ),
      ],
    );
  }
}
