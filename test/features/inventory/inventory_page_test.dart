import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:pey_app/core/errors/api_failure.dart';
import 'package:pey_app/features/inventory/presentation/pages/inventory_page.dart';
import 'package:pey_app/features/inventory/presentation/viewmodels/inventory_view_model.dart';

import '../../helpers/fake_inventory.dart';

Future<InventoryViewModel> _pump(
  WidgetTester tester,
  FakeInventoryRepository repo, {
  required bool canEdit,
}) async {
  final vm = inventoryViewModel(repo);
  await vm.refresh();
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: vm,
      child: MaterialApp(
        home: Scaffold(
          body: InventoryPage(canEdit: canEdit, onOpenHistory: (_) {}),
        ),
      ),
    ),
  );
  return vm;
}

Future<void> _openMovement(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Opciones del carril 1'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Recargar, ajustar o merma'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('solo lectura: existencias sin botones de edición', (tester) async {
    await _pump(tester, FakeInventoryRepository(), canEdit: false);

    expect(find.text('Gomitas'), findsOneWidget);
    expect(find.text('Pocas piezas'), findsOneWidget);
    expect(find.byTooltip('Opciones del carril 1'), findsNothing);
    expect(find.text('Agregar carril'), findsNothing);
  });

  testWidgets('sin conexión conserva los datos y no deja editar', (tester) async {
    final repo = FakeInventoryRepository();
    final vm = await _pump(tester, repo, canEdit: true);

    repo.offline = true;
    await vm.refresh();
    await tester.pump();

    expect(find.text('Gomitas'), findsOneWidget);
    expect(find.textContaining('Sin conexión'), findsOneWidget);
    final add = tester.widget<ButtonStyleButton>(
      find.ancestor(of: find.text('Agregar carril'), matching: find.bySubtype<ButtonStyleButton>()),
    );
    expect(add.onPressed, isNull);
  });

  testWidgets('un rechazo del servidor se muestra sin cerrar el formulario', (tester) async {
    final repo = FakeInventoryRepository()
      ..saveError = const ApiFailure(
        'Datos inválidos',
        status: 400,
        fieldErrors: {'quantity': 'Supera la capacidad'},
      );
    await _pump(tester, repo, canEdit: true);
    await _openMovement(tester);

    await tester.enterText(find.byType(TextFormField).first, '5');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Supera la capacidad'), findsOneWidget);
    expect(find.text('Datos inválidos'), findsOneWidget);
    expect(find.text('Guardar'), findsOneWidget);

    repo.saveError = null;
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();
    expect(repo.movements, 1);
    expect(find.text('Guardar'), findsNothing);
  });
}
