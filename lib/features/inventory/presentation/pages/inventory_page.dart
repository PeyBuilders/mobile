import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/viewmodels/load_status.dart';
import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../../../core/shared/widgets/app_error_view.dart';
import '../../../../core/shared/widgets/app_loading_view.dart';
import '../../../../core/shared/widgets/app_stale_banner.dart';
import '../../domain/entities/lane_entity.dart';
import '../components/edit_lane_dialog.dart';
import '../components/lane_card.dart';
import '../components/restock_dialog.dart';
import '../viewmodels/inventory_view_model.dart';

/// Pestaña Inventario: existencias por carril, recargar y editar.
class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  Future<void> _restock(BuildContext context, LaneEntity lane) async {
    final vm = context.read<InventoryViewModel>();
    final stock = await showDialog<int>(
      context: context,
      builder: (_) => RestockDialog(lane: lane),
    );
    if (stock == null) return;
    final ok = await vm.restock(lane.id, stock);
    if (context.mounted) {
      _notify(context, ok ? 'Carril ${lane.number} recargado' : vm.actionError);
    }
  }

  Future<void> _edit(BuildContext context, LaneEntity lane) async {
    final vm = context.read<InventoryViewModel>();
    final result = await showDialog<(String, double)>(
      context: context,
      builder: (_) => EditLaneDialog(lane: lane),
    );
    if (result == null) return;
    final ok = await vm.updateLane(lane.id, productName: result.$1, price: result.$2);
    if (context.mounted) {
      _notify(context, ok ? 'Carril ${lane.number} actualizado' : vm.actionError);
    }
  }

  void _notify(BuildContext context, String? message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message ?? 'No se pudo guardar')));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<InventoryViewModel>();

    if (vm.data == null) {
      return vm.status == LoadStatus.error
          ? AppErrorView(message: vm.errorMessage ?? 'Sin conexión', onRetry: vm.refresh)
          : const AppLoadingView(label: 'Cargando inventario');
    }

    final lanes = vm.lanes;
    return RefreshIndicator(
      onRefresh: vm.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (vm.isStale) ...[
            AppStaleBanner(lastUpdated: vm.lastUpdated),
            const SizedBox(height: 12),
          ],
          if (lanes.isEmpty)
            const AppEmptyView(
              icon: Icons.inventory_2_outlined,
              message: 'La máquina no tiene carriles registrados',
            ),
          for (final lane in lanes) ...[
            LaneCard(
              key: ValueKey(lane.id),
              lane: lane,
              onRestock: () => _restock(context, lane),
              onEdit: () => _edit(context, lane),
              busy: vm.busyLaneId == lane.id,
            ),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
