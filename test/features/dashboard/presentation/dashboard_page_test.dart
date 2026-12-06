import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pey_app/features/dashboard/domain/usecases/get_today_summary_usecase.dart';
import 'package:pey_app/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:pey_app/features/dashboard/presentation/viewmodels/dashboard_view_model.dart';

import 'dashboard_test_helpers.dart';

Future<DashboardViewModel> _loadedVm(FakeDashboardRepository repo) async {
  final vm = DashboardViewModel(
    getTodaySummary: GetTodaySummaryUseCase(repo),
    clock: () => DateTime(2026, 12, 8, 13, 4),
  );
  await vm.refresh();
  return vm;
}

Widget _app(DashboardViewModel vm, {void Function(int)? onOpenSale}) =>
    ChangeNotifierProvider.value(
      value: vm,
      child: MaterialApp(
        home: Scaffold(
          body: DashboardPage(
            onOpenSale: onOpenSale ?? (_) {},
            onOpenSales: () {},
            onOpenInventory: () {},
          ),
        ),
      ),
    );

void main() {
  setUpAll(() => initializeDateFormatting('es_MX'));

  testWidgets('muestra ingresos, ventas y el pago sin entregar antes que el stock bajo', (
    tester,
  ) async {
    final vm = await _loadedVm(FakeDashboardRepository());
    await tester.pumpWidget(_app(vm));

    expect(find.text('\$345.00'), findsOneWidget);
    expect(find.textContaining('23 ventas'), findsOneWidget);

    final paid = tester.getTopLeft(find.text('Pago de \$20 sin entregar'));
    final low = tester.getTopLeft(find.text('Carril 2: quedan 2'));
    expect(paid.dy, lessThan(low.dy));
  });

  testWidgets('con isStale muestra el aviso con la hora de los datos', (tester) async {
    final repo = FakeDashboardRepository();
    final vm = await _loadedVm(repo);
    repo.fail = true;
    await vm.refresh();
    await tester.pumpWidget(_app(vm));

    expect(find.text('Sin conexión, mostrando datos de 13:04'), findsOneWidget);
  });

  testWidgets('tocar el pago sin entregar abre la venta', (tester) async {
    int? opened;
    final vm = await _loadedVm(FakeDashboardRepository());
    await tester.pumpWidget(_app(vm, onOpenSale: (id) => opened = id));

    await tester.tap(find.text('Pago de \$20 sin entregar'));
    expect(opened, 81);
  });

  testWidgets('error sin datos muestra reintentar', (tester) async {
    final vm = DashboardViewModel(
      getTodaySummary: GetTodaySummaryUseCase(FakeDashboardRepository(fail: true)),
    );
    await vm.refresh();
    await tester.pumpWidget(_app(vm));

    expect(find.text('Sin conexión'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
