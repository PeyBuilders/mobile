import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/lane_entity.dart';

class LaneCard extends StatelessWidget {
  const LaneCard({
    super.key,
    required this.lane,
    required this.onRestock,
    required this.onEdit,
    this.busy = false,
  });

  final LaneEntity lane;
  final VoidCallback onRestock;
  final VoidCallback onEdit;

  /// Mientras se guarda, los botones se deshabilitan.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ratio = lane.capacity == 0 ? 0.0 : lane.stock / lane.capacity;
    final barColor = lane.isEmpty
        ? AppColors.danger
        : lane.isLow
        ? AppColors.warning
        : AppColors.success;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Carril ${lane.number}',
                        style: text.labelLarge?.copyWith(color: AppColors.inkMuted),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lane.productName,
                        style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                Text(
                  Formatters.money(lane.price),
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: ratio.clamp(0, 1).toDouble(),
                      minHeight: 8,
                      color: barColor,
                      backgroundColor: AppColors.neutralContainer,
                      semanticsLabel: 'Existencias del carril ${lane.number}',
                      semanticsValue: '${(ratio.clamp(0, 1) * 100).round()}',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${lane.stock} / ${lane.capacity}',
                  style: text.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: AppTheme.tabularFigures,
                  ),
                ),
              ],
            ),
            if (lane.isEmpty || lane.isLow) ...[
              const SizedBox(height: 8),
              Text(
                lane.isEmpty ? 'Vacío: la venta está bloqueada' : 'Quedan pocas piezas',
                style: text.bodySmall?.copyWith(
                  color: lane.isEmpty ? AppColors.danger : AppColors.warning,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    label: 'Editar carril ${lane.number}',
                    button: true,
                    excludeSemantics: true,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      onPressed: busy ? null : onEdit,
                      child: const Text('Editar'),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Semantics(
                    label: busy
                        ? 'Guardando carril ${lane.number}'
                        : 'Recargar carril ${lane.number}',
                    button: true,
                    excludeSemantics: true,
                    child: FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                      onPressed: busy ? null : onRestock,
                      child: busy
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Recargar'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
