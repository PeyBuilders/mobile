import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/shared/widgets/app_dialogs.dart';
import '../../../../core/shared/widgets/app_text_field.dart';
import '../../../../core/shared/widgets/app_button.dart';
import '../../domain/entities/notification_settings_entity.dart';
import '../viewmodels/notifications_view_model.dart';

class NotificationSettingsForm extends StatefulWidget {
  const NotificationSettingsForm({super.key, required this.viewModel, required this.settings});

  final NotificationsViewModel viewModel;
  final NotificationSettingsEntity settings;

  @override
  State<NotificationSettingsForm> createState() => _NotificationSettingsFormState();
}

class _NotificationSettingsFormState extends State<NotificationSettingsForm> {
  final _formKey = GlobalKey<FormState>();
  late final _chat = TextEditingController(text: widget.settings.telegramChatId ?? '');
  late bool _email = widget.settings.notifyEmail;

  @override
  void dispose() {
    _chat.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final vm = widget.viewModel;
    final ok = await vm.save(_email, _chat.text.trim());
    if (mounted) {
      showAppMessage(context, ok ? 'Avisos guardados' : vm.submitError ?? 'No se pudo guardar');
    }
  }

  Future<void> _test() async {
    final vm = widget.viewModel;
    final ok = await vm.sendTest();
    if (mounted) {
      showAppMessage(context, ok ? vm.testResult!.detail : vm.submitError ?? 'No se pudo enviar');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            controller: _chat,
            label: 'ID de chat de Telegram',
            keyboardType: const TextInputType.numberWithOptions(signed: true),
            validator: Validators.telegramChatId,
            errorText: vm.fieldErrors['telegramChatId'],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Avisos por correo'),
            subtitle: const Text('Se guarda, pero el servidor aún no envía correos'),
            value: _email,
            onChanged: (value) => setState(() => _email = value),
          ),
          AppButton(label: 'Guardar', isLoading: vm.isBusy, onPressed: vm.canSubmit ? _save : null),
          TextButton(
            onPressed: vm.canSubmit ? _test : null,
            child: const Text('Enviar aviso de prueba'),
          ),
        ],
      ),
    );
  }
}
