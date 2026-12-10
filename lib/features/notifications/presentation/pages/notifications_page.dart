import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/notification_settings_entity.dart';
import '../components/notification_settings_form.dart';
import '../viewmodels/notifications_view_model.dart';

class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<NotificationsViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Notificaciones')),
      body: AppAsyncBody<NotificationSettingsEntity>(
        viewModel: vm,
        builder: (settings) => [
          const Text(
            'Recibe un mensaje cuando un carril se esté quedando vacío '
            'o haya un pago por devolver.',
            style: TextStyle(color: AppColors.inkMuted),
          ),
          const SizedBox(height: 16),
          NotificationSettingsForm(viewModel: vm, settings: settings),
        ],
      ),
    );
  }
}
