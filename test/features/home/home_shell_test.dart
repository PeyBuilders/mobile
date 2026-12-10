import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pey_app/features/machines/presentation/components/machine_pin.dart';
import 'package:pey_app/core/utils/geo_point.dart';
import 'package:pey_app/core/utils/money.dart';
import 'package:pey_app/features/dashboard/domain/entities/daily_sales_entity.dart';
import 'package:pey_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:pey_app/features/dashboard/domain/usecases/get_daily_sales_usecase.dart';
import 'package:pey_app/features/dashboard/presentation/viewmodels/dashboard_view_model.dart';
import 'package:pey_app/features/home/presentation/components/home_shell.dart';
import 'package:pey_app/features/machines/domain/entities/dashboard_machine_entity.dart';
import 'package:pey_app/features/machines/domain/entities/machine_entity.dart';
import 'package:pey_app/features/machines/domain/entities/machine_event_entity.dart';
import 'package:pey_app/features/machines/domain/entities/machine_key_entity.dart';
import 'package:pey_app/features/machines/domain/repositories/machine_repository.dart';
import 'package:pey_app/features/machines/domain/usecases/get_dashboard_machines_usecase.dart';
import 'package:pey_app/features/machines/domain/usecases/get_machine_usecase.dart';
import 'package:pey_app/features/machines/presentation/viewmodels/machine_selection_view_model.dart';
import 'package:pey_app/features/sales/domain/entities/sale_entity.dart';
import 'package:pey_app/features/sales/domain/repositories/sales_repository.dart';
import 'package:pey_app/features/sales/domain/usecases/get_sales_usecase.dart';
import 'package:pey_app/features/sales/presentation/viewmodels/sales_view_model.dart';

import '../../helpers/fake_inventory.dart';
import '../../helpers/fake_tile_provider.dart';

class _FakeMachines implements MachineRepository {
  _FakeMachines({required this.isOwner});

  final bool isOwner;
  int statusCalls = 0;

  @override
  Future<List<DashboardMachineEntity>> getDashboardMachines() async => [
    DashboardMachineEntity(
      id: 1,
      name: 'Cafetería',
      isOwner: isOwner,
      location: const GeoPoint(19.43, -99.13),
    ),
  ];

  @override
  Future<MachineEntity> getMachine(int machineId) async {
    statusCalls++;
    return const MachineEntity(id: 1, name: 'Cafetería', active: true, online: false);
  }

  @override
  Future<List<MachineEntity>> getMachines() async => const [];

  @override
  Future<MachineKeyEntity> createMachine(String name, String location) =>
      throw UnimplementedError();

  @override
  Future<void> updateMachine(
    int machineId,
    String name,
    String location, {
    GeoPoint? point,
  }) async {}

  @override
  Future<void> setMachineActive(int machineId, bool active) async {}

  @override
  Future<MachineKeyEntity> rotateKey(int machineId) => throw UnimplementedError();

  @override
  Future<List<MachineEventEntity>> getEvents(int machineId) async => const [];
}

class _FakeDashboard implements DashboardRepository {
  @override
  Future<DailySalesEntity> getDailySales(int machineId, String date) async =>
      const DailySalesEntity(attempts: 3, paidCount: 2, revenue: Money(3350));
}

class _FakeSales implements SalesRepository {
  @override
  Future<List<SaleEntity>> getSales(int machineId, {int limit = 200}) async => const [];
}

/// Las pestañas ocultas tienen un indicador girando: `pumpAndSettle` no termina.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<_FakeMachines> _pump(WidgetTester tester, {required bool isOwner}) async {
  final machines = _FakeMachines(isOwner: isOwner);
  final selection = MachineSelectionViewModel(
    getDashboardMachines: GetDashboardMachinesUseCase(machines),
  );
  await selection.refresh();
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: selection,
      child: MaterialApp(
        home: HomeShell(
          onLogout: () {},
          mapTileProvider: FakeTileProvider(),
          createDashboard: (machine) => DashboardViewModel(
            machineId: machine.id,
            isOwner: machine.isOwner,
            getDailySales: GetDailySalesUseCase(_FakeDashboard()),
            getSales: GetSalesUseCase(_FakeSales()),
            getMachine: GetMachineUseCase(machines),
          ),
          createSales: (id) =>
              SalesViewModel(getSales: GetSalesUseCase(_FakeSales()), machineId: id),
          createInventory: (_) => inventoryViewModel(FakeInventoryRepository()),
        ),
      ),
    ),
  );
  await _settle(tester);
  return machines;
}

void main() {
  testWidgets('el dueño ve ingresos, aviso de desconexión y la administración', (tester) async {
    await _pump(tester, isOwner: true);

    expect(find.text('\$33.50'), findsOneWidget);
    expect(find.byIcon(MachinePin.icon), findsOneWidget);
    expect(find.textContaining('desconectada'), findsOneWidget);
    expect(find.byKey(const ValueKey('urgent-alerts-badge')), findsWidgets);

    await tester.tap(find.text('Más'));
    await _settle(tester);
    expect(find.text('Máquinas'), findsOneWidget);
    expect(find.text('Devoluciones'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('el jurado solo ve: sin administración ni estado de máquina', (tester) async {
    final machines = await _pump(tester, isOwner: false);

    expect(find.text('Solo lectura'), findsOneWidget);
    expect(machines.statusCalls, 0);

    await tester.tap(find.text('Inventario'));
    await _settle(tester);
    expect(find.text('Agregar carril'), findsNothing);

    await tester.tap(find.text('Más'));
    await _settle(tester);
    expect(find.text('Máquinas'), findsNothing);
    expect(find.text('Perfil'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
