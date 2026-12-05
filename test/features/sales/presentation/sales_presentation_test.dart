import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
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

SaleEntity _sale(int id, int minute, {SaleStatus status = SaleStatus.delivered, DateTime? resolvedAt}) =>
    SaleEntity(
      id: id,
      laneId: 1,
      productName: 'Gomitas',
      amount: 15,
      status: status,
      createdAt: DateTime(2026, 12, 8, 12, minute),
      resolvedAt: resolvedAt,
      codiReference: 'CODI$id',
    );

class _FakeSalesRepository implements SalesRepository {
  _FakeSalesRepository(this.sales);

  List<SaleEntity> sales;
  DateTime? requestedDate;

  @override
  Future<List<SaleEntity>> getSales(DateTime date) async {
    requestedDate = date;
    return sales;
  }

  @override
  Future<SaleEntity> getSale(int id) async => sales.firstWhere((s) => s.id == id);

  @override
  Future<SaleEntity> resolveSale(int id) async =>
      _sale(id, 0, status: SaleStatus.failed, resolvedAt: DateTime(2026, 12, 8, 13));
}

SaleDetailViewModel _detailVm(_FakeSalesRepository repo) => SaleDetailViewModel(
      getSale: GetSaleUseCase(repo),
      resolveSale: ResolveSaleUseCase(repo),
    );

Widget _wrap<T extends ChangeNotifier>(T vm, Widget child) => ChangeNotifierProvider<T>.value(
      value: vm,
      child: MaterialApp(home: Scaffold(body: child)),
    );

void main() {
  setUpAll(() => initializeDateFormatting('es_MX'));

  test('ventas se ordenan por createdAt descendente y se piden del día de hoy', () async {
    final repo = _FakeSalesRepository([_sale(1, 5), _sale(2, 30), _sale(3, 10)]);
    final vm = SalesViewModel(getSales: GetSalesUseCase(repo), today: () => DateTime(2026, 12, 8, 13));
    await vm.refresh();

    expect(vm.sales.map((s) => s.id), [2, 3, 1]);
    expect(repo.requestedDate, DateTime(2026, 12, 8, 13));
  });

  test('resolve actualiza la venta y needsAttention pasa a false', () async {
    final repo = _FakeSalesRepository([_sale(9, 0, status: SaleStatus.failed)]);
    final vm = _detailVm(repo);
    await vm.load(9);
    expect(vm.sale?.needsAttention, isTrue);

    final ok = await vm.resolve();

    expect(ok, isTrue);
    expect(vm.sale?.needsAttention, isFalse);
    expect(vm.isResolving, isFalse);
  });

  testWidgets('lista vacía muestra "Aún no hay ventas hoy"', (tester) async {
    final vm = SalesViewModel(getSales: GetSalesUseCase(_FakeSalesRepository([])));
    await vm.refresh();
    await tester.pumpWidget(_wrap(vm, SalesPage(onOpenSale: (_) {})));

    expect(find.text('Aún no hay ventas hoy'), findsOneWidget);
  });

  testWidgets('botón "Marcar como atendida" solo con venta failed sin resolver', (tester) async {
    final repo = _FakeSalesRepository([
      _sale(9, 0, status: SaleStatus.failed),
      _sale(10, 1),
    ]);

    final failedVm = _detailVm(repo);
    await failedVm.load(9);
    await tester.pumpWidget(_wrap(failedVm, const SaleDetailPage()));
    expect(find.text('Marcar como atendida'), findsOneWidget);
    expect(find.text('CODI9'), findsOneWidget);

    final deliveredVm = _detailVm(repo);
    await deliveredVm.load(10);
    await tester.pumpWidget(_wrap(deliveredVm, const SaleDetailPage()));
    expect(find.text('Marcar como atendida'), findsNothing);
  });

  testWidgets('estado desconocido se muestra como "Desconocido"', (tester) async {
    final vm = SalesViewModel(
      getSales: GetSalesUseCase(_FakeSalesRepository([_sale(1, 0, status: SaleStatus.unknown)])),
    );
    await vm.refresh();
    await tester.pumpWidget(_wrap(vm, SalesPage(onOpenSale: (_) {})));

    expect(find.text('Desconocido'), findsOneWidget);
  });
}
