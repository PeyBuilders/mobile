import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../../../core/shared/widgets/app_announcer.dart';
import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../../../core/shared/widgets/app_poll_scope.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../dashboard/presentation/pages/dashboard_page.dart';
import '../../../dashboard/presentation/viewmodels/dashboard_view_model.dart';
import '../../../inventory/presentation/pages/inventory_page.dart';
import '../../../inventory/presentation/viewmodels/inventory_view_model.dart';
import '../../../machines/domain/entities/dashboard_machine_entity.dart';
import '../../../machines/presentation/viewmodels/machine_selection_view_model.dart';
import '../../../machines/presentation/components/machines_map.dart';
import '../../../sales/domain/entities/sale_entity.dart';
import '../../../sales/presentation/pages/sales_page.dart';
import '../../../sales/presentation/viewmodels/sales_view_model.dart';
import 'machine_title.dart';
import 'more_menu.dart';

/// Pestañas Hoy, Ventas, Inventario y Más de la máquina elegida. Solo consulta
/// la pestaña visible (Hoy siempre, para el aviso de alertas).
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.onLogout,
    required this.createDashboard,
    required this.createSales,
    required this.createInventory,
    this.mapTileProvider,
  });

  final VoidCallback onLogout;
  final DashboardViewModel Function(DashboardMachineEntity machine) createDashboard;
  final SalesViewModel Function(int machineId) createSales;
  final InventoryViewModel Function(int machineId) createInventory;

  /// Solo para pruebas: evita pedir mosaicos a la red.
  final TileProvider? mapTileProvider;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _titles = ['Hoy', 'Ventas', 'Inventario', 'Más'];
  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  void _openSale(SaleEntity sale) =>
      Navigator.of(context).pushNamed(AppRouter.saleDetail, arguments: sale);

  @override
  Widget build(BuildContext context) {
    final selection = context.watch<MachineSelectionViewModel>();
    final machine = selection.selected;
    if (machine == null) return _scaffold(urgent: false, tabs: _noMachineTabs(selection));

    // La llave recrea los ViewModels al cambiar de máquina.
    return MultiProvider(
      key: ValueKey((machine.id, machine.isOwner)),
      providers: [
        ChangeNotifierProvider(create: (_) => widget.createDashboard(machine)),
        ChangeNotifierProvider(create: (_) => widget.createSales(machine.id)),
        ChangeNotifierProvider(create: (_) => widget.createInventory(machine.id)),
      ],
      child: Builder(
        builder: (context) {
          final urgent = context.select<DashboardViewModel, bool>((vm) => vm.hasUrgentAlerts);
          // Con otra pantalla encima no se consulta nada.
          final visible = ModalRoute.of(context)?.isCurrent ?? true;
          return _scaffold(
            urgent: urgent,
            tabs: [
              _tab(
                index: 0,
                active: visible,
                viewModel: context.read<DashboardViewModel>(),
                child: DashboardPage(
                  onOpenSale: _openSale,
                  onOpenSales: () => _select(1),
                  map: (covered) => MachinesMap(
                    machines: selection.machines,
                    selectedId: machine.id,
                    onSelect: selection.select,
                    tileProvider: widget.mapTileProvider,
                    covered: covered,
                  ),
                  onOpenRefunds: machine.isOwner
                      ? () => Navigator.of(context).pushNamed(AppRouter.refunds)
                      : null,
                ),
              ),
              _tab(
                index: 1,
                active: visible && _index == 1,
                viewModel: context.read<SalesViewModel>(),
                child: SalesPage(
                  onOpenSale: _openSale,
                  onOpenRecommendation: machine.isOwner
                      ? () =>
                            Navigator.of(context)
                                .pushNamed(AppRouter.recommendation, arguments: machine.id)
                      : null,
                  onOpenProducts: () =>
                      Navigator.of(context)
                          .pushNamed(AppRouter.productSales, arguments: machine.id),
                ),
              ),
              _tab(
                index: 2,
                active: visible && _index == 2,
                viewModel: context.read<InventoryViewModel>(),
                child: InventoryPage(
                  canEdit: machine.isOwner,
                  onOpenHistory: (lane) => Navigator.of(context).pushNamed(
                    AppRouter.movements,
                    arguments: (machineId: machine.id, laneId: lane.laneId),
                  ),
                ),
              ),
              MoreMenu(onLogout: widget.onLogout),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _noMachineTabs(MachineSelectionViewModel selection) {
    final empty = AppAsyncBody<List<DashboardMachineEntity>>(
      viewModel: selection,
      builder: (_) => [
        const AppEmptyView(icon: Icons.storefront_outlined, message: 'Aún no tienes máquinas'),
        Center(
          child: FilledButton(
            onPressed: () async {
              await Navigator.of(context).pushNamed(AppRouter.machines);
              await selection.refresh();
            },
            child: const Text('Registrar máquina'),
          ),
        ),
      ],
    );
    return [SafeArea(child: empty), empty, empty, MoreMenu(onLogout: widget.onLogout)];
  }

  Widget _scaffold({required bool urgent, required List<Widget> tabs}) => Scaffold(
    // "Hoy" no lleva barra: el mapa llega hasta arriba.
    appBar: _index == 0
        ? null
        : AppBar(
            // "Más" no depende de la máquina elegida: va sin selector.
            title: _index == 3 ? Text(_titles[_index]) : MachineTitle(section: _titles[_index]),
          ),
    // Solo se construye la pestaña visible de las vacías (comparten widget).
    body: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: IndexedStack(index: _index, children: tabs),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: _select,
      destinations: [
        NavigationDestination(
          icon: _badge(urgent, const Icon(Icons.today_outlined)),
          selectedIcon: _badge(urgent, const Icon(Icons.today)),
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
        const NavigationDestination(icon: Icon(Icons.menu), label: 'Más'),
      ],
    ),
  );

  Widget _badge(bool urgent, Widget icon) => urgent
      ? Badge(
          key: const ValueKey('urgent-alerts-badge'),
          backgroundColor: AppColors.danger,
          child: icon,
        )
      : icon;

  Widget _tab({
    required int index,
    required bool active,
    required PollingViewModel<Object?> viewModel,
    required Widget child,
  }) {
    final hidden = _index != index;
    return ExcludeFocus(
      excluding: hidden,
      child: AppAnnouncer(
        // Solo la pestaña visible habla, salvo Hoy, cuyas alertas importan siempre.
        messages: hidden && index != 0 ? const Stream<String>.empty() : viewModel.announcements,
        child: AppPollScope(
          active: active,
          onStart: viewModel.startPolling,
          onStop: viewModel.stopPolling,
          child: child,
        ),
      ),
    );
  }
}
