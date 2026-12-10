import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../machines/presentation/viewmodels/machine_selection_view_model.dart';

/// Título de la barra con selector cuando hay más de una máquina.
class MachineTitle extends StatelessWidget {
  const MachineTitle({super.key, required this.section});

  final String section;

  @override
  Widget build(BuildContext context) {
    final selection = context.watch<MachineSelectionViewModel>();
    final selected = selection.selected;
    if (selected == null) return Text(section);
    final label = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(section),
        Text(
          selected.isOwner ? selected.name : '${selected.name} · solo lectura',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
    if (selection.machines.length < 2) return label;
    return PopupMenuButton<int>(
      tooltip: 'Cambiar de máquina',
      onSelected: selection.select,
      itemBuilder: (_) => [
        for (final machine in selection.machines)
          CheckedPopupMenuItem(
            value: machine.id,
            checked: machine.id == selected.id,
            child: Text(machine.name),
          ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: label),
          const Icon(Icons.arrow_drop_down),
        ],
      ),
    );
  }
}
