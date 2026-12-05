import 'dart:math';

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
import 'package:pey_app/features/inventory/domain/usecases/get_lanes_usecase.dart';
import 'package:pey_app/features/inventory/domain/usecases/restock_lane_usecase.dart';
import 'package:pey_app/features/inventory/domain/usecases/update_lane_usecase.dart';
import 'package:pey_app/features/inventory/presentation/viewmodels/inventory_view_model.dart';
import 'package:pey_app/features/sales/data/datasources/sales_fake_datasource_impl.dart';
import 'package:pey_app/features/sales/data/repositories/sales_repository_impl.dart';
import 'package:pey_app/features/sales/domain/usecases/get_sales_usecase.dart';
import 'package:pey_app/features/sales/presentation/viewmodels/sales_view_model.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es_MX'));

  testWidgets('Hoy sigue consultando para el aviso; Ventas e Inventario solo si están visibles', (
    tester,
  ) async {
    final store = FakeMachineStore(random: Random(1), saleProbability: 0);
    final dashboard = DashboardViewModel(
      getTodaySummary: GetTodaySummaryUseCase(
        DashboardRepositoryImpl(DashboardFakeDatasourceImpl(store)),
      ),
    );
    final sales = SalesViewModel(
      getSales: GetSalesUseCase(SalesRepositoryImpl(SalesFakeDatasourceImpl(store))),
    );
    final inventoryRepo = InventoryRepositoryImpl(InventoryFakeDatasourceImpl(store));
    final inventory = InventoryViewModel(
      getLanes: GetLanesUseCase(inventoryRepo),
      restockLane: RestockLaneUseCase(inventoryRepo),
      updateLane: UpdateLaneUseCase(inventoryRepo),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: dashboard),
          ChangeNotifierProvider.value(value: sales),
          ChangeNotifierProvider.value(value: inventory),
        ],
        child: MaterialApp(home: HomeShell(onLogout: () {})),
      ),
    );
    await tester.pump();

    expect(dashboard.isPolling, isTrue);
    expect(sales.isPolling, isFalse);
    expect(inventory.isPolling, isFalse);

    await tester.tap(find.text('Ventas'));
    await tester.pump();

    expect(dashboard.isPolling, isTrue);
    expect(sales.isPolling, isTrue);
    expect(inventory.isPolling, isFalse);

    await tester.tap(find.text('Inventario'));
    await tester.pump();

    expect(sales.isPolling, isFalse);
    expect(inventory.isPolling, isTrue);

    await tester.pumpWidget(const SizedBox());
    expect(inventory.isPolling, isFalse);
  });
}
