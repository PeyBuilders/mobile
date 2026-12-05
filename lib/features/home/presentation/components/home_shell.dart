import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/shared/widgets/app_announcer.dart';
import '../../../../core/shared/widgets/app_poll_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';
import '../../../dashboard/presentation/viewmodels/dashboard_view_model.dart';
import '../../../inventory/presentation/pages/inventory_page.dart';
import '../../../inventory/presentation/viewmodels/inventory_view_model.dart';
import '../../../sales/presentation/pages/sales_page.dart';
import '../../../sales/presentation/viewmodels/sales_view_model.dart';

/// Pestañas Hoy, Ventas e Inventario. Solo consulta la pestaña visible.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _titles = ['Hoy', 'Ventas', 'Inventario'];
  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  void _openSale(int saleId) =>
      Navigator.of(context).pushNamed(AppRouter.saleDetail, arguments: saleId);

  @override
  Widget build(BuildContext context) {
    final dashboard = context.read<DashboardViewModel>();
    final urgent = context.select<DashboardViewModel, bool>((vm) => vm.hasUrgentAlerts);
    // Con otra pantalla encima (detalle de venta) no se consulta nada.
    final visible = ModalRoute.of(context)?.isCurrent ?? true;
    final title = _index == 0 ? 'Hoy · ${Formatters.dayMonth(DateTime.now())}' : _titles[_index];
    final sales = context.read<SalesViewModel>();
    final inventory = context.read<InventoryViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          PopupMenuButton<void>(
            tooltip: 'Más opciones',
            icon: const Icon(Icons.more_vert),
            itemBuilder: (_) => [
              PopupMenuItem(
                onTap: widget.onLogout,
                child: const ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Cerrar sesión'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: [
          // Hoy consulta aunque no sea la pestaña visible: de ahí sale el aviso
          // de alertas urgentes en la barra de navegación.
          _tab(
            index: 0,
            active: visible,
            onStart: dashboard.startPolling,
            onStop: dashboard.stopPolling,
            announcements: dashboard.announcements,
            child: DashboardPage(
              onOpenSale: _openSale,
              onOpenSales: () => _select(1),
              onOpenInventory: () => _select(2),
            ),
          ),
          _tab(
            index: 1,
            active: visible && _index == 1,
            onStart: sales.startPolling,
            onStop: sales.stopPolling,
            announcements: sales.announcements,
            child: SalesPage(onOpenSale: _openSale),
          ),
          _tab(
            index: 2,
            active: visible && _index == 2,
            onStart: inventory.startPolling,
            onStop: inventory.stopPolling,
            announcements: inventory.announcements,
            child: const InventoryPage(),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          NavigationDestination(
            icon: _urgentBadge(urgent, const Icon(Icons.today_outlined)),
            selectedIcon: _urgentBadge(urgent, const Icon(Icons.today)),
            label: 'Hoy',
            tooltip: urgent ? 'Hoy, hay alertas urgentes' : 'Hoy',
          ),
          const NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Ventas',
          ),
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Inventario',
          ),
        ],
      ),
    );
  }

  Widget _urgentBadge(bool urgent, Widget icon) => urgent
      ? Badge(
          key: const ValueKey('urgent-alerts-badge'),
          backgroundColor: AppColors.danger,
          child: icon,
        )
      : icon;

  Widget _tab({
    required int index,
    required bool active,
    required VoidCallback onStart,
    required VoidCallback onStop,
    required Stream<String> announcements,
    required Widget child,
  }) {
    final hidden = _index != index;
    return ExcludeFocus(
      excluding: hidden,
      child: AppAnnouncer(
        // Solo la pestaña visible habla, salvo Hoy, cuyas alertas urgentes importan siempre.
        messages: hidden && index != 0 ? const Stream<String>.empty() : announcements,
        child: AppPollScope(active: active, onStart: onStart, onStop: onStop, child: child),
      ),
    );
  }
}
