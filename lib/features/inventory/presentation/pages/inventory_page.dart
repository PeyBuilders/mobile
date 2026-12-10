import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../../../core/shared/widgets/app_form_dialog.dart';
import '../../../../core/shared/widgets/app_form_field.dart';
import '../../domain/entities/lane_stock_entity.dart';
import '../components/lane_card.dart';
import '../components/lane_menu.dart';
import '../viewmodels/inventory_view_model.dart';

/// Pestaña Inventario: existencias por carril. Solo el dueño puede editar.
class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key, required this.canEdit, required this.onOpenHistory});

  final bool canEdit;
  final void Function(LaneStockEntity lane) onOpenHistory;

  Future<void> _addLane(BuildContext context, InventoryViewModel vm) => AppFormDialog.show(
    context,
    title: 'Nuevo carril',
    viewModel: vm,
    fields: [
      AppFormField(
        name: 'laneNumber',
        label: 'Número de carril',
        keyboardType: TextInputType.number,
        validator: (value, _) => Validators.laneNumber(value),
      ),
      AppFormField(
        name: 'capacity',
        label: 'Capacidad',
        initial: '10',
        keyboardType: TextInputType.number,
        validator: (value, _) => Validators.capacity(value),
      ),
      AppFormField(
        name: 'lowStockThreshold',
        label: 'Avisar cuando queden',
        initial: '2',
        keyboardType: TextInputType.number,
        validator: (value, _) => Validators.threshold(value),
      ),
    ],
    onSubmit: (values) => vm.createLane(
      int.parse(values['laneNumber']!),
      int.parse(values['capacity']!),
      int.parse(values['lowStockThreshold']!),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<InventoryViewModel>();
    return AppAsyncBody<List<LaneStockEntity>>(
      viewModel: vm,
      loadingLabel: 'Cargando inventario',
      builder: (lanes) => [
        if (lanes.isEmpty)
          const AppEmptyView(
            icon: Icons.inventory_2_outlined,
            message: 'La máquina no tiene carriles registrados',
          ),
        for (final lane in lanes) ...[
          LaneCard(
            key: ValueKey(lane.laneId),
            lane: lane,
            actions: canEdit
                ? LaneMenu(viewModel: vm, lane: lane, onOpenHistory: () => onOpenHistory(lane))
                : null,
          ),
        ],
        if (canEdit) const SizedBox(height: 16),
        if (canEdit)
          OutlinedButton.icon(
            onPressed: vm.canSubmit ? () => _addLane(context, vm) : null,
            icon: const Icon(Icons.add),
            label: const Text('Agregar carril'),
          ),
      ],
    );
  }
}
