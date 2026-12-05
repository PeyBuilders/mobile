import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pey_app/core/errors/failures.dart';
import 'package:pey_app/features/inventory/domain/entities/lane_entity.dart';
import 'package:pey_app/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:pey_app/features/inventory/domain/usecases/get_lanes_usecase.dart';
import 'package:pey_app/features/inventory/domain/usecases/restock_lane_usecase.dart';
import 'package:pey_app/features/inventory/domain/usecases/update_lane_usecase.dart';
import 'package:pey_app/features/inventory/presentation/pages/inventory_page.dart';
import 'package:pey_app/features/inventory/presentation/viewmodels/inventory_view_model.dart';

LaneEntity _lane(int id, int stock, {String name = 'Papas', double price = 20}) => LaneEntity(
  id: id,
  number: id,
  productName: name,
  price: price,
  stock: stock,
  capacity: 10,
  lowStockThreshold: 2,
);

class _FakeInventoryRepository implements InventoryRepository {
  _FakeInventoryRepository(this.lanes, {this.failSave = false});

  final List<LaneEntity> lanes;
  final bool failSave;

  @override
  Future<List<LaneEntity>> getLanes() async => lanes;

  @override
  Future<LaneEntity> restock(int laneId, int stock) async {
    if (failSave) throw const ServerFailure('No se pudo guardar la recarga');
    return _lane(laneId, stock);
  }

  @override
  Future<LaneEntity> updateLane(
    int laneId, {
    required String productName,
    required double price,
  }) async => _lane(laneId, 5, name: productName, price: price);
}

InventoryViewModel _vm(_FakeInventoryRepository repo) => InventoryViewModel(
  getLanes: GetLanesUseCase(repo),
  restockLane: RestockLaneUseCase(repo),
  updateLane: UpdateLaneUseCase(repo),
);

void main() {
  setUpAll(() => initializeDateFormatting('es_MX'));

  test('restock exitoso reemplaza el carril con la respuesta', () async {
    final vm = _vm(_FakeInventoryRepository([_lane(1, 6), _lane(2, 2)]));
    await vm.refresh();

    final ok = await vm.restock(2, 10);

    expect(ok, isTrue);
    expect(vm.lanes.map((l) => l.stock), [6, 10]);
  });

  test('restock fallido devuelve false con mensaje y conserva el carril', () async {
    final vm = _vm(_FakeInventoryRepository([_lane(2, 2)], failSave: true));
    await vm.refresh();

    final ok = await vm.restock(2, 10);

    expect(ok, isFalse);
    expect(vm.actionError, 'No se pudo guardar la recarga');
    expect(vm.lanes.single.stock, 2);
  });

  test('updateLane reemplaza nombre y precio', () async {
    final vm = _vm(_FakeInventoryRepository([_lane(1, 6)]));
    await vm.refresh();

    await vm.updateLane(1, productName: 'Chicles', price: 12.5);

    expect(vm.lanes.single.productName, 'Chicles');
    expect(vm.lanes.single.price, 12.5);
  });

  testWidgets('carril vacío muestra "Vacío: la venta está bloqueada"', (tester) async {
    final vm = _vm(_FakeInventoryRepository([_lane(1, 0), _lane(2, 2)]));
    await vm.refresh();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: vm,
        child: const MaterialApp(home: Scaffold(body: InventoryPage())),
      ),
    );

    expect(find.text('Vacío: la venta está bloqueada'), findsOneWidget);
    expect(find.text('Quedan pocas piezas'), findsOneWidget);
  });

  testWidgets('recargar desde el diálogo guarda la capacidad propuesta', (tester) async {
    final vm = _vm(_FakeInventoryRepository([_lane(2, 2)]));
    await vm.refresh();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: vm,
        child: const MaterialApp(home: Scaffold(body: InventoryPage())),
      ),
    );

    await tester.tap(find.text('Recargar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(vm.lanes.single.stock, 10);
    expect(find.text('10 / 10'), findsOneWidget);
  });
}
