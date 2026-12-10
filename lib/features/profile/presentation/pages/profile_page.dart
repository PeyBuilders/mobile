import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/widgets/app_list_row.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/shared/widgets/app_dialogs.dart';
import '../../../../core/shared/widgets/app_form_dialog.dart';
import '../../../../core/shared/widgets/app_form_field.dart';
import '../../../../core/shared/widgets/app_info_row.dart';
import '../../domain/entities/profile_entity.dart';
import '../viewmodels/profile_view_model.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.canEdit, required this.onDeleted});

  /// `false` para el usuario de solo lectura.
  final bool canEdit;
  final VoidCallback onDeleted;

  Future<void> _editName(BuildContext context, ProfileViewModel vm, ProfileEntity profile) =>
      AppFormDialog.show(
        context,
        title: 'Editar nombre',
        viewModel: vm,
        fields: [
          AppFormField(
            name: 'name',
            label: 'Nombre',
            initial: profile.name,
            validator: (value, _) => Validators.name(value),
          ),
          AppFormField(
            name: 'secondName',
            label: 'Segundo nombre (opcional)',
            initial: profile.secondName ?? '',
          ),
          AppFormField(
            name: 'lastName',
            label: 'Apellido',
            initial: profile.lastName,
            validator: (value, _) => Validators.lastName(value),
          ),
          AppFormField(
            name: 'secondLastName',
            label: 'Segundo apellido (opcional)',
            initial: profile.secondLastName ?? '',
          ),
        ],
        onSubmit: vm.updateName,
      );

  Future<void> _editEmail(BuildContext context, ProfileViewModel vm, ProfileEntity profile) =>
      AppFormDialog.show(
        context,
        title: 'Cambiar correo',
        viewModel: vm,
        fields: [
          AppFormField(
            name: 'email',
            label: 'Correo',
            initial: profile.email,
            keyboardType: TextInputType.emailAddress,
            validator: (value, _) => Validators.email(value),
          ),
        ],
        onSubmit: (values) => vm.updateEmail(values['email']!),
      );

  Future<void> _delete(BuildContext context, ProfileViewModel vm) async {
    final ok = await confirmAppAction(
      context,
      title: 'Eliminar cuenta',
      message: 'Se borran tus máquinas, carriles y productos. No se puede deshacer.',
      confirmLabel: 'Eliminar',
    );
    if (!ok) return;
    final deleted = await vm.deleteAccount();
    if (!context.mounted) return;
    if (deleted) return onDeleted();
    showAppMessage(context, vm.submitError ?? 'No se pudo eliminar la cuenta');
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProfileViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: AppAsyncBody<ProfileEntity>(
        viewModel: vm,
        builder: (profile) => [
          AppInfoRow(label: 'Nombre', value: profile.fullName),
          AppInfoRow(label: 'Correo', value: profile.email),
          if (canEdit) ...[
            const SizedBox(height: 16),
            AppListRow(
              icon: Icons.badge_outlined,
              title: 'Editar nombre',
              trailing: const Icon(Icons.chevron_right),
              onTap: vm.canSubmit ? () => _editName(context, vm, profile) : null,
            ),
            AppListRow(
              icon: Icons.alternate_email,
              title: 'Cambiar correo',
              trailing: const Icon(Icons.chevron_right),
              onTap: vm.canSubmit ? () => _editEmail(context, vm, profile) : null,
            ),
            AppListRow(
              icon: Icons.delete_outline,
              color: AppColors.danger,
              title: 'Eliminar cuenta',
              onTap: vm.canSubmit ? () => _delete(context, vm) : null,
            ),
          ],
        ],
      ),
    );
  }
}
