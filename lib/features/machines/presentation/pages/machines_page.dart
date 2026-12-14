import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/widgets/app_list_row.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/shared/widgets/app_chip.dart';
import '../../../../core/shared/widgets/app_dialogs.dart';
import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../../../core/shared/widgets/app_form_dialog.dart';
import '../../../../core/shared/widgets/app_form_field.dart';
import '../../../../core/utils/geo_point.dart';
import '../../domain/entities/machine_entity.dart';
import '../components/machine_key_dialog.dart';
import '../viewmodels/machines_view_model.dart';

class MachinesPage extends StatelessWidget {
  const MachinesPage({
    super.key,
    required this.onOpenEvents,
    required this.onOpenViewers,
    required this.onPickLocation,
  });

  final void Function(int machineId) onOpenEvents;
  final void Function(int machineId) onOpenViewers;
  final Future<GeoPoint?> Function(GeoPoint? current) onPickLocation;

  Future<void> _locate(BuildContext context, MachinesViewModel vm, MachineEntity machine) async {
    final point = await onPickLocation(machine.location);
    if (point == null) return;
    final saved = await vm.setLocation(machine, point);
    if (!context.mounted) return;
    showAppMessage(
      context,
      saved ? 'Ubicación guardada' : vm.submitError ?? 'El servidor aún no guarda la ubicación',
    );
  }

  Future<void> _showKey(BuildContext context, MachinesViewModel vm) async {
    final key = vm.takeKey();
    if (key == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => MachineKeyDialog(machineKey: key),
    );
  }

  Future<void> _form(BuildContext context, MachinesViewModel vm, [MachineEntity? machine]) async {
    final saved = await AppFormDialog.show(
      context,
      title: machine == null ? 'Nueva máquina' : 'Editar máquina',
      viewModel: vm,
      fields: [
        AppFormField(
          name: 'name',
          label: 'Nombre',
          initial: machine?.name ?? '',
          maxLength: 100,
          validator: (value, _) => Validators.machineName(value),
        ),
        AppFormField(
          name: 'locationName',
          label: 'Ubicación (opcional)',
          initial: machine?.locationName ?? '',
          maxLength: 150,
        ),
      ],
      onSubmit: (v) => machine == null
          ? vm.create(v['name']!, v['locationName']!)
          : vm.edit(machine.id, v['name']!, v['locationName']!),
    );
    if (saved && context.mounted) await _showKey(context, vm);
  }

  Future<void> _toggle(BuildContext context, MachinesViewModel vm, MachineEntity machine) async {
    if (!await vm.setActive(machine.id, !machine.active) && context.mounted) {
      showAppMessage(context, vm.submitError ?? 'No se pudo guardar');
    }
  }

  Future<void> _rotate(BuildContext context, MachinesViewModel vm, MachineEntity machine) async {
    final ok = await confirmAppAction(
      context,
      title: 'Rotar clave de ${machine.name}',
      message: 'La clave actual deja de servir: tendrás que cargar la nueva en la máquina.',
      confirmLabel: 'Rotar',
    );
    if (!ok) return;
    final rotated = await vm.rotateKey(machine.id);
    if (!context.mounted) return;
    if (!rotated) return showAppMessage(context, vm.submitError ?? 'No se pudo rotar la clave');
    await _showKey(context, vm);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MachinesViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Máquinas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: vm.canSubmit ? () => _form(context, vm) : null,
        icon: const Icon(Icons.add),
        label: const Text('Registrar'),
      ),
      body: AppAsyncBody<List<MachineEntity>>(
        viewModel: vm,
        builder: (machines) => [
          if (machines.isEmpty)
            const AppEmptyView(icon: Icons.storefront_outlined, message: 'Aún no tienes máquinas'),
          for (final machine in machines)
            AppListRow(
              icon: Icons.storefront_outlined,
              color: machine.online ? AppColors.success : AppColors.inkMuted,
              title: machine.name,
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (machine.locationName != null) Text(machine.locationName!),
                  if (machine.lastSeenAt != null)
                    Text('Último latido: ${Formatters.dateTime(machine.lastSeenAt!)}'),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: [
                      machine.online
                          ? const AppChip(
                              label: 'En línea',
                              color: AppColors.success,
                              background: AppColors.successContainer,
                            )
                          : const AppChip(label: 'Desconectada'),
                      if (!machine.active) const AppChip(label: 'Desactivada'),
                    ],
                  ),
                ],
              ),
              trailing: PopupMenuButton<VoidCallback>(
                tooltip: 'Opciones de ${machine.name}',
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    enabled: vm.canSubmit,
                    value: () => _form(context, vm, machine),
                    child: const Text('Editar'),
                  ),
                  PopupMenuItem(
                    enabled: vm.canSubmit,
                    value: () => _locate(context, vm, machine),
                    child: const Text('Ubicar en el mapa'),
                  ),
                  PopupMenuItem(
                    enabled: vm.canSubmit,
                    value: () => _toggle(context, vm, machine),
                    child: Text(machine.active ? 'Desactivar' : 'Activar'),
                  ),
                  PopupMenuItem(
                    enabled: vm.canSubmit,
                    value: () => _rotate(context, vm, machine),
                    child: const Text('Rotar clave'),
                  ),
                  PopupMenuItem(
                    value: () => onOpenViewers(machine.id),
                    child: const Text('Acceso de jurado'),
                  ),
                  PopupMenuItem(
                    value: () => onOpenEvents(machine.id),
                    child: const Text('Ver eventos'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
