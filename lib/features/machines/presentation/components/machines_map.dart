import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/shared/widgets/app_chip.dart';
import '../../../../core/shared/widgets/app_map.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/dashboard_machine_entity.dart';
import 'machine_pin.dart';

/// Mapa con un marcador por máquina ubicada; tocar uno la elige.
class MachinesMap extends StatelessWidget {
  const MachinesMap({
    super.key,
    required this.machines,
    required this.selectedId,
    required this.onSelect,
    this.tileProvider,
    this.covered = const EdgeInsets.all(48),
  });

  final List<DashboardMachineEntity> machines;
  final int? selectedId;
  final void Function(int machineId) onSelect;

  /// Margen que tapa lo que va encima del mapa.
  final EdgeInsets covered;
  final TileProvider? tileProvider;

  Marker _marker(DashboardMachineEntity machine) {
    final selected = machine.id == selectedId;
    final color = switch (machine.online) {
      true => AppColors.success,
      false => AppColors.danger,
      null => AppColors.info,
    };
    final state = machine.online == null
        ? ''
        : machine.online!
        ? ', en línea'
        : ', desconectada';
    final place = machine.locationName == null ? '' : ', ${machine.locationName}';
    return Marker(
      point: AppMap.latLng(machine.location!),
      width: 150,
      height: 104,
      child: Semantics(
        button: true,
        selected: selected,
        label: '${machine.name}$place$state',
        child: MachinePin(
          name: machine.name,
          color: color,
          selected: selected,
          tooltip: '${machine.name}$place',
          onTap: () => onSelect(machine.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final placed = machines.where((m) => m.location != null).toList();
    final map = AppMap(
      // La llave reencuadra el mapa cuando cambian las ubicaciones.
      key: ValueKey(Object.hashAll(placed.map((m) => m.location))),
      points: [for (final machine in placed) machine.location!],
      // La elegida se pinta al final para quedar encima.
      markers: [
        for (final machine in placed)
          if (machine.id != selectedId) _marker(machine),
        for (final machine in placed)
          if (machine.id == selectedId) _marker(machine),
      ],
      tileProvider: tileProvider,
      fitPadding: covered,
      attributionAlignment: Alignment.topRight,
    );
    final missing = machines.length - placed.length;
    if (placed.isNotEmpty && missing == 0) return map;
    if (placed.isNotEmpty) {
      return Stack(
        children: [
          map,
          Positioned(
            top: 40,
            left: 16,
            child: SafeArea(
              child: AppChip(
                label: missing == 1
                    ? '1 expendedora sin ubicación'
                    : '$missing expendedoras sin ubicación',
              ),
            ),
          ),
        ],
      );
    }
    return Stack(
      children: [
        map,
        Positioned(
          top: 80,
          left: 16,
          right: 16,
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.map_outlined),
              title: const Text('Sin máquinas en el mapa'),
              subtitle: Text(
                machines.any((m) => m.isOwner)
                    ? 'Ubícalas desde Más → Máquinas'
                    : 'El dueño aún no marca su ubicación',
              ),
            ),
          ),
        ),
      ],
    );
  }
}
