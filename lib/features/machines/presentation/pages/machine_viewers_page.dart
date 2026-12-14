import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/shared/widgets/app_dialogs.dart';
import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../../../core/shared/widgets/app_form_dialog.dart';
import '../../../../core/shared/widgets/app_form_field.dart';
import '../../../../core/shared/widgets/app_list_row.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/machine_viewer_entity.dart';
import '../viewmodels/machine_viewers_view_model.dart';

class MachineViewersPage extends StatelessWidget {
  const MachineViewersPage({super.key});

  Future<void> _add(BuildContext context, MachineViewersViewModel vm) => AppFormDialog.show(
    context,
    title: 'Dar acceso de jurado',
    viewModel: vm,
    submitLabel: 'Dar acceso',
    fields: [
      AppFormField(
        name: 'email',
        label: 'Correo de la cuenta',
        helper: 'La persona debe estar registrada',
        keyboardType: TextInputType.emailAddress,
        validator: (value, _) => Validators.email(value),
      ),
    ],
    onSubmit: (values) => vm.add(values['email']!),
  );

  Future<void> _remove(
    BuildContext context,
    MachineViewersViewModel vm,
    MachineViewerEntity viewer,
  ) async {
    final ok = await confirmAppAction(
      context,
      title: 'Quitar acceso',
      message: '${viewer.email} dejará de ver esta máquina.',
      confirmLabel: 'Quitar',
    );
    if (!ok) return;
    if (!await vm.remove(viewer.userId) && context.mounted) {
      showAppMessage(context, vm.submitError ?? 'No se pudo quitar el acceso');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MachineViewersViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Acceso de jurado')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: vm.canSubmit ? () => _add(context, vm) : null,
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Dar acceso'),
      ),
      body: AppAsyncBody<List<MachineViewerEntity>>(
        viewModel: vm,
        builder: (viewers) => [
          if (viewers.isEmpty)
            const AppEmptyView(
              icon: Icons.visibility_outlined,
              message: 'Nadie más ve esta máquina',
            ),
          for (final viewer in viewers)
            AppListRow(
              icon: Icons.visibility_outlined,
              title: viewer.email,
              subtitle: Text('Solo lectura desde ${Formatters.dateTime(viewer.createdAt)}'),
              trailing: IconButton(
                tooltip: 'Quitar acceso a ${viewer.email}',
                icon: const Icon(Icons.person_remove_outlined),
                onPressed: vm.canSubmit ? () => _remove(context, vm, viewer) : null,
              ),
            ),
        ],
      ),
    );
  }
}
