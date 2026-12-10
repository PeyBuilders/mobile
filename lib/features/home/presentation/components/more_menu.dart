import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/widgets/app_list_row.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/router/app_router.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../../machines/presentation/viewmodels/machine_selection_view_model.dart';
import 'profile_header.dart';

/// Pestaña Más: perfil, administración (solo dueño) y cerrar sesión.
class MoreMenu extends StatelessWidget {
  const MoreMenu({super.key, required this.onLogout});

  final VoidCallback onLogout;

  Future<void> _open(BuildContext context, String route, {Object? arguments}) async {
    final selection = context.read<MachineSelectionViewModel>();
    await Navigator.of(context).pushNamed(route, arguments: arguments);
    // Pudo cambiar la lista de máquinas.
    await selection.refresh();
  }

  Widget _entry(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String detail,
    required String route,
  }) => AppListRow(
    icon: icon,
    color: AppColors.ink,
    title: label,
    subtitle: Text(detail, style: const TextStyle(color: AppColors.inkMuted, fontSize: 12)),
    trailing: const Icon(Icons.chevron_right, color: AppColors.inkMuted),
    onTap: () => _open(context, route),
  );

  @override
  Widget build(BuildContext context) {
    final selection = context.watch<MachineSelectionViewModel>();
    final canManage = selection.canManage;
    final user = context.watch<AuthViewModel?>()?.user;
    final count = selection.machines.length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        ProfileHeader(
          title: user == null ? 'Perfil' : '${user.name} ${user.lastName}'.trim(),
          subtitle: user?.email ?? 'Nombre y correo',
          onTap: () => _open(context, AppRouter.profile, arguments: canManage),
        ),
        if (canManage) ...[
          const Padding(
            padding: EdgeInsets.only(top: 16, bottom: 4),
            child: Text('Administración', style: TextStyle(color: AppColors.inkMuted)),
          ),
          _entry(
            context,
            icon: Icons.storefront_outlined,
            label: 'Máquinas',
            detail: count == 1 ? '1 registrada' : '$count registradas',
            route: AppRouter.machines,
          ),
          _entry(
            context,
            icon: Icons.fastfood_outlined,
            label: 'Productos',
            detail: 'Lo que vendes',
            route: AppRouter.products,
          ),
          _entry(
            context,
            icon: Icons.currency_exchange,
            label: 'Devoluciones',
            detail: 'Pagos que hay que regresar',
            route: AppRouter.refunds,
          ),
          _entry(
            context,
            icon: Icons.notifications_outlined,
            label: 'Notificaciones',
            detail: 'Avisos por correo o Telegram',
            route: AppRouter.notifications,
          ),
        ],
        const SizedBox(height: 32),
        TextButton.icon(
          onPressed: onLogout,
          style: TextButton.styleFrom(
            foregroundColor: AppColors.danger,
            minimumSize: const Size.fromHeight(52),
          ),
          icon: const Icon(Icons.logout),
          label: const Text('Cerrar sesión'),
        ),
      ],
    );
  }
}
