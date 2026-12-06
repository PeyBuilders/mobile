import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pey_app/core/fake/fake_machine_store.dart';
import 'package:pey_app/features/dashboard/data/datasources/dashboard_fake_datasource_impl.dart';
import 'package:pey_app/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:pey_app/features/dashboard/domain/usecases/get_today_summary_usecase.dart';
import 'package:pey_app/features/dashboard/presentation/viewmodels/dashboard_view_model.dart';
import 'package:pey_app/features/home/presentation/components/home_shell.dart';
import 'package:pey_app/features/inventory/data/datasources/inventory_fake_datasource_impl.dart';
import 'package:pey_app/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:pey_app/features/inventory/domain/entities/lane_entity.dart';
import 'package:pey_app/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:pey_app/features/inventory/domain/usecases/get_lanes_usecase.dart';
import 'package:pey_app/features/inventory/domain/usecases/restock_lane_usecase.dart';
import 'package:pey_app/features/inventory/domain/usecases/update_lane_usecase.dart';
import 'package:pey_app/features/inventory/presentation/viewmodels/inventory_view_model.dart';
import 'package:pey_app/features/sales/data/datasources/sales_fake_datasource_impl.dart';
import 'package:pey_app/features/sales/data/repositories/sales_repository_impl.dart';
import 'package:pey_app/features/sales/domain/entities/sale_entity.dart';
import 'package:pey_app/features/sales/domain/entities/sale_status.dart';
import 'package:pey_app/features/sales/domain/repositories/sales_repository.dart';
import 'package:pey_app/features/sales/domain/usecases/get_sale_usecase.dart';
import 'package:pey_app/features/sales/domain/usecases/get_sales_usecase.dart';
import 'package:pey_app/features/sales/domain/usecases/resolve_sale_usecase.dart';
import 'package:pey_app/features/sales/presentation/pages/sale_detail_page.dart';
import 'package:pey_app/features/sales/presentation/pages/sales_page.dart';
import 'package:pey_app/features/sales/presentation/viewmodels/sale_detail_view_model.dart';
import 'package:pey_app/features/sales/presentation/viewmodels/sales_view_model.dart';

SaleEntity _sale(int id, SaleStatus status, {DateTime? resolvedAt}) => SaleEntity(
  id: id,
  laneId: 1,
  productName: 'Gomitas',
  amount: 15,
  status: status,
  createdAt: DateTime(2026, 12, 8, 12, id),
  resolvedAt: resolvedAt,
  codiReference: 'CODI$id',
);

class _SalesRepo implements SalesRepository {
  _SalesRepo(this.sales);
  final List<SaleEntity> sales;
  int resolveCalls = 0;

  @override
  Future<List<SaleEntity>> getSales(DateTime date) async => sales;
  @override
  Future<SaleEntity> getSale(int id) async => sales.firstWhere((s) => s.id == id);
  @override
  Future<SaleEntity> resolveSale(int id) async {
    resolveCalls++;
    return _sale(id, SaleStatus.failed, resolvedAt: DateTime(2026, 12, 8, 13));
  }
}

class _SlowInventoryRepo implements InventoryRepository {
  final completer = Completer<LaneEntity>();
  final lane = const LaneEntity(
    id: 2,
    number: 2,
    productName: 'Papas',
    price: 20,
    stock: 2,
    capacity: 10,
    lowStockThreshold: 2,
  );

  @override
  Future<List<LaneEntity>> getLanes() async => [lane];
  @override
  Future<LaneEntity> restock(int laneId, int stock) => completer.future;
  @override
  Future<LaneEntity> updateLane(int laneId, {required String productName, required double price}) =>
      completer.future;
}

Widget _wrap<T extends ChangeNotifier>(T vm, Widget child) => ChangeNotifierProvider<T>.value(
  value: vm,
  child: MaterialApp(home: Scaffold(body: child)),
);

void main() {
  setUpAll(() => initializeDateFormatting('es_MX'));

  testWidgets('Ventas: el total solo suma lo cobrado', (tester) async {
    final vm = SalesViewModel(
      getSales: GetSalesUseCase(
        _SalesRepo([_sale(1, SaleStatus.delivered), _sale(2, SaleStatus.expired)]),
      ),
    );
    await vm.refresh();
    await tester.pumpWidget(_wrap(vm, SalesPage(onOpenSale: (_) {})));

    expect(find.textContaining('\$15.00 cobrados'), findsOneWidget);
  });

  testWidgets('Marcar como atendida pide confirmación antes de guardar', (tester) async {
    final repo = _SalesRepo([_sale(9, SaleStatus.failed)]);
    final vm = SaleDetailViewModel(
      getSale: GetSaleUseCase(repo),
      resolveSale: ResolveSaleUseCase(repo),
    );
    await vm.load(9);
    await tester.pumpWidget(_wrap(vm, const SaleDetailPage()));

    await tester.tap(find.text('Marcar como atendida'));
    await tester.pumpAndSettle();
    expect(repo.resolveCalls, 0);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(repo.resolveCalls, 0);

    await tester.tap(find.text('Marcar como atendida'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sí, marcar atendida'));
    await tester.pumpAndSettle();
    expect(repo.resolveCalls, 1);
  });

  testWidgets('la referencia CoDi se puede copiar', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String?;
      }
      return null;
    });
    final repo = _SalesRepo([_sale(9, SaleStatus.failed)]);
    final vm = SaleDetailViewModel(
      getSale: GetSaleUseCase(repo),
      resolveSale: ResolveSaleUseCase(repo),
    );
    await vm.load(9);
    await tester.pumpWidget(_wrap(vm, const SaleDetailPage()));

    await tester.tap(find.byTooltip('Copiar referencia'));
    await tester.pump();

    expect(copied, 'CODI9');
    expect(find.text('Referencia copiada'), findsOneWidget);
  });

  test('Inventario: busyLaneId mientras se guarda una recarga', () async {
    final repo = _SlowInventoryRepo();
    final vm = InventoryViewModel(
      getLanes: GetLanesUseCase(repo),
      restockLane: RestockLaneUseCase(repo),
      updateLane: UpdateLaneUseCase(repo),
    );
    await vm.refresh();

    final saving = vm.restock(2, 10);
    expect(vm.busyLaneId, 2);

    repo.completer.complete(repo.lane);
    await saving;
    expect(vm.busyLaneId, isNull);
  });

  testWidgets('la pestaña Hoy muestra un aviso si hay alertas urgentes', (tester) async {
    final store = FakeMachineStore(random: Random(1), saleProbability: 0);
    final inventoryRepo = InventoryRepositoryImpl(InventoryFakeDatasourceImpl(store));
    final dashboard = DashboardViewModel(
      getTodaySummary: GetTodaySummaryUseCase(
        DashboardRepositoryImpl(DashboardFakeDatasourceImpl(store)),
      ),
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: dashboard),
          ChangeNotifierProvider.value(
            value: SalesViewModel(
              getSales: GetSalesUseCase(SalesRepositoryImpl(SalesFakeDatasourceImpl(store))),
            ),
          ),
          ChangeNotifierProvider.value(
            value: InventoryViewModel(
              getLanes: GetLanesUseCase(inventoryRepo),
              restockLane: RestockLaneUseCase(inventoryRepo),
              updateLane: UpdateLaneUseCase(inventoryRepo),
            ),
          ),
        ],
        child: MaterialApp(home: HomeShell(onLogout: () {})),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const ValueKey('urgent-alerts-badge')), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
  });
}
