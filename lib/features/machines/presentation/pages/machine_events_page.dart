import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/widgets/app_list_row.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../domain/entities/machine_event_entity.dart';
import '../viewmodels/machine_events_view_model.dart';

class MachineEventsPage extends StatelessWidget {
  const MachineEventsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MachineEventsViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Eventos de la máquina')),
      body: AppAsyncBody<List<MachineEventEntity>>(
        viewModel: vm,
        builder: (events) => [
          if (events.isEmpty) const AppEmptyView(icon: Icons.history, message: 'Sin eventos'),
          for (final event in events)
            AppListRow(
              icon: Icons.sensors,
              title: event.type,
              subtitle: Text([Formatters.dateTime(event.createdAt), ?event.message].join(' · ')),
            ),
        ],
      ),
    );
  }
}
