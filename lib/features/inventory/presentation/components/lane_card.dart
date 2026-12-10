import 'package:material_ui/material_ui.dart';

import '../../../../core/shared/widgets/app_divided.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/shared/widgets/app_chip.dart';
import '../../domain/entities/lane_stock_entity.dart';
import '../../domain/entities/stock_status.dart';

class LaneCard extends StatelessWidget {
  const LaneCard({super.key, required this.lane, this.actions});

  final LaneStockEntity lane;

  /// Menú de edición; `null` en modo solo lectura.
  final Widget? actions;

  (String, Color, Color) get _status => switch (lane.status) {
    StockStatus.ok => ('Disponible', AppColors.success, AppColors.successContainer),
    StockStatus.low => ('Pocas piezas', AppColors.warning, AppColors.warningContainer),
    StockStatus.empty => ('Vacío', AppColors.danger, AppColors.dangerContainer),
  };

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (label, color, background) = _status;
    return AppDivided(
      padding: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Carril ${lane.laneNumber}', style: text.labelLarge),
                    Text(lane.productName ?? 'Sin producto', style: text.titleMedium),
                  ],
                ),
              ),
              if (lane.price != null) Text(Formatters.money(lane.price!), style: text.titleMedium),
              ?actions,
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: lane.capacity == 0 ? 0 : (lane.stock / lane.capacity).clamp(0, 1).toDouble(),
            minHeight: 4,
            borderRadius: BorderRadius.circular(8),
            color: color,
            backgroundColor: AppColors.neutralContainer,
            semanticsLabel: 'Existencias del carril ${lane.laneNumber}',
          ),
          const SizedBox(height: 8),
          Text(
            'Disponible ${lane.available} · Físico ${lane.stock} de ${lane.capacity}'
            ' · Reservado ${lane.reserved}',
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              AppChip(label: label, color: color, background: background),
              if (!lane.enabled) const AppChip(label: 'Deshabilitado'),
            ],
          ),
        ],
      ),
    );
  }
}
