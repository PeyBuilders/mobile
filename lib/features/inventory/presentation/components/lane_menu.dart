import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/money.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/shared/widgets/app_dialogs.dart';
import '../../../../core/shared/widgets/app_form_dialog.dart';
import '../../../../core/shared/widgets/app_form_field.dart';
import '../../domain/entities/lane_stock_entity.dart';
import '../../domain/entities/movement_type.dart';
import '../viewmodels/inventory_view_model.dart';

/// Acciones del dueño sobre un carril.
class LaneMenu extends StatelessWidget {
  const LaneMenu({
    super.key,
    required this.viewModel,
    required this.lane,
    required this.onOpenHistory,
  });

  final InventoryViewModel viewModel;
  final LaneStockEntity lane;
  final VoidCallback onOpenHistory;

  @override
  Widget build(BuildContext context) {
    final canEdit = viewModel.canSubmit;
    return PopupMenuButton<Future<void> Function()>(
      tooltip: 'Opciones del carril ${lane.laneNumber}',
      onSelected: (action) => action(),
      itemBuilder: (_) => [
        if (lane.productId != null)
          PopupMenuItem(
            enabled: canEdit,
            value: () => _movement(context),
            child: const Text('Recargar, ajustar o merma'),
          ),
        PopupMenuItem(value: () async => onOpenHistory(), child: const Text('Historial')),
        PopupMenuItem(
          enabled: canEdit,
          value: () => _assign(context),
          child: Text(lane.productId == null ? 'Asignar producto' : 'Cambiar producto o precio'),
        ),
        if (lane.productId != null)
          PopupMenuItem(
            enabled: canEdit,
            value: () => _confirm(
              context,
              title: 'Vaciar carril ${lane.laneNumber}',
              message: 'Se quitan el producto y el precio.',
              label: 'Vaciar',
              action: () => viewModel.clearProduct(lane.laneId),
            ),
            child: const Text('Vaciar'),
          ),
        PopupMenuItem(
          enabled: canEdit,
          value: () => _configure(context),
          child: const Text('Capacidad y aviso'),
        ),
        PopupMenuItem(
          enabled: canEdit,
          value: () => _run(context, () => viewModel.setEnabled(lane.laneId, !lane.enabled)),
          child: Text(lane.enabled ? 'Deshabilitar' : 'Habilitar'),
        ),
        PopupMenuItem(
          enabled: canEdit,
          value: () => _confirm(
            context,
            title: 'Borrar carril ${lane.laneNumber}',
            message: 'Si el carril ya tiene ventas no se puede borrar.',
            label: 'Borrar',
            action: () => viewModel.deleteLane(lane.laneId),
          ),
          child: const Text('Borrar'),
        ),
      ],
    );
  }

  Future<void> _movement(BuildContext context) => AppFormDialog.show(
    context,
    title: 'Movimiento del carril ${lane.laneNumber}',
    viewModel: viewModel,
    fields: [
      const AppFormField(
        name: 'type',
        label: 'Tipo',
        initial: 'restock',
        options: {'restock': 'Recarga', 'waste': 'Merma', 'adjustment': 'Ajuste por conteo'},
      ),
      AppFormField(
        name: 'quantity',
        label: 'Piezas',
        helper: 'El ajuste admite negativos, ej. -2',
        keyboardType: const TextInputType.numberWithOptions(signed: true),
        validator: (value, values) =>
            Validators.quantity(value, signed: values['type'] == 'adjustment'),
      ),
      const AppFormField(name: 'reason', label: 'Motivo (opcional)', maxLength: 160),
    ],
    onSubmit: (values) => viewModel.recordMovement(
      lane.laneId,
      MovementType.values.byName(values['type']!),
      int.parse(values['quantity']!),
      values['reason']!,
    ),
  );

  Future<void> _assign(BuildContext context) async {
    final products = await viewModel.loadProducts();
    if (!context.mounted) return;
    if (products == null || products.isEmpty) {
      showAppMessage(
        context,
        products == null
            ? 'No se pudieron cargar los productos'
            : 'Primero crea un producto activo en Más → Productos',
      );
      return;
    }
    await AppFormDialog.show(
      context,
      title: 'Producto del carril ${lane.laneNumber}',
      viewModel: viewModel,
      fields: [
        AppFormField(
          name: 'productId',
          label: 'Producto',
          initial: '${lane.productId ?? ''}',
          options: {for (final p in products) '${p.id}': p.name},
          validator: (value, _) => value == null ? 'Elige un producto' : null,
        ),
        AppFormField(
          name: 'price',
          label: 'Precio (MXN)',
          initial: lane.price?.plain ?? '',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value, _) => Validators.price(value),
        ),
      ],
      onSubmit: (values) => viewModel.assignProduct(
        lane.laneId,
        int.parse(values['productId']!),
        Money.parse(values['price']!),
      ),
    );
  }

  Future<void> _configure(BuildContext context) => AppFormDialog.show(
    context,
    title: 'Carril ${lane.laneNumber}',
    viewModel: viewModel,
    fields: [
      AppFormField(
        name: 'capacity',
        label: 'Capacidad',
        initial: '${lane.capacity}',
        keyboardType: TextInputType.number,
        validator: (value, _) => Validators.capacity(value),
      ),
      AppFormField(
        name: 'lowStockThreshold',
        label: 'Avisar cuando queden',
        initial: '${lane.lowStockThreshold}',
        keyboardType: TextInputType.number,
        validator: (value, _) => Validators.threshold(value),
      ),
    ],
    onSubmit: (values) => viewModel.updateLane(
      lane.laneId,
      int.parse(values['capacity']!),
      int.parse(values['lowStockThreshold']!),
    ),
  );

  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String label,
    required Future<bool> Function() action,
  }) async {
    final ok = await confirmAppAction(context, title: title, message: message, confirmLabel: label);
    if (ok && context.mounted) await _run(context, action);
  }

  Future<void> _run(BuildContext context, Future<bool> Function() action) async {
    if (!await action() && context.mounted) {
      showAppMessage(context, viewModel.submitError ?? 'No se pudo guardar');
    }
  }
}
