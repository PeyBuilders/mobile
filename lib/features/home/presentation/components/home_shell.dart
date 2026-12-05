import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/shared/widgets/app_poll_scope.dart';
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
    final sales = context.read<SalesViewModel>();
    final inventory = context.read<InventoryViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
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
          AppPollScope(
            active: _index == 0,
            onStart: dashboard.startPolling,
            onStop: dashboard.stopPolling,
            child: DashboardPage(
              onOpenSale: _openSale,
              onOpenSales: () => _select(1),
              onOpenInventory: () => _select(2),
            ),
          ),
          AppPollScope(
            active: _index == 1,
            onStart: sales.startPolling,
            onStop: sales.stopPolling,
            child: SalesPage(onOpenSale: _openSale),
          ),
          AppPollScope(
            active: _index == 2,
            onStart: inventory.startPolling,
            onStop: inventory.stopPolling,
            child: const InventoryPage(),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: 'Hoy',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Ventas',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Inventario',
          ),
        ],
      ),
    );
  }
}
