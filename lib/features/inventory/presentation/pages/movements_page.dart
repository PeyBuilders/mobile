import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/widgets/app_list_row.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../domain/entities/movement_type.dart';
import '../../domain/entities/stock_movement_entity.dart';
import '../viewmodels/movements_view_model.dart';

class MovementsPage extends StatelessWidget {
  const MovementsPage({super.key});

  static const Map<MovementType, String> _labels = {
    MovementType.restock: 'Recarga',
    MovementType.waste: 'Merma',
    MovementType.adjustment: 'Ajuste',
  };

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MovementsViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Historial del carril')),
      body: AppAsyncBody<List<StockMovementEntity>>(
        viewModel: vm,
        builder: (movements) => [
          if (movements.isEmpty)
            const AppEmptyView(icon: Icons.history, message: 'Sin movimientos'),
          for (final movement in movements)
            AppListRow(
              icon: switch (movement.type) {
                MovementType.restock => Icons.add_box_outlined,
                MovementType.waste => Icons.delete_outline,
                MovementType.adjustment => Icons.tune,
              },
              color: switch (movement.type) {
                MovementType.restock => AppColors.success,
                MovementType.waste => AppColors.danger,
                MovementType.adjustment => AppColors.info,
              },
              title: _labels[movement.type]!,
              subtitle: Text(
                [Formatters.dateTime(movement.createdAt), ?movement.reason].join(' · '),
              ),
              trailing: Text(
                '${movement.quantityDelta > 0 ? '+' : ''}${movement.quantityDelta}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
        ],
      ),
    );
  }
}
