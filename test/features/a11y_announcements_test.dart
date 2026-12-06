import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pey_app/core/errors/failures.dart';
import 'package:pey_app/features/dashboard/domain/entities/alert_entity.dart';
import 'package:pey_app/features/dashboard/domain/entities/alert_type.dart';
import 'package:pey_app/features/dashboard/domain/entities/dashboard_summary_entity.dart';
import 'package:pey_app/features/dashboard/domain/entities/machine_status_entity.dart';
import 'package:pey_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:pey_app/features/dashboard/domain/usecases/get_today_summary_usecase.dart';
import 'package:pey_app/features/dashboard/presentation/viewmodels/dashboard_view_model.dart';
import 'package:pey_app/features/inventory/domain/entities/lane_entity.dart';
import 'package:pey_app/features/inventory/presentation/components/edit_lane_dialog.dart';

DashboardSummaryEntity _summary({List<AlertEntity> alerts = const [], bool online = true}) =>
    DashboardSummaryEntity(
      date: DateTime(2026, 12, 8),
      revenue: 0,
      salesCount: 0,
      yesterdayRevenue: 0,
      yesterdaySalesCount: 0,
      machine: MachineStatusEntity(online: online),
      alerts: alerts,
      recentSales: const [],
    );

class _ScriptedRepo implements DashboardRepository {
  _ScriptedRepo(this.responses);
  final List<Object> responses;

  @override
  Future<DashboardSummaryEntity> getTodaySummary() async {
    final next = responses.length > 1 ? responses.removeAt(0) : responses.first;
    if (next is Failure) throw next;
    return next as DashboardSummaryEntity;
  }
}

const _paid81 = AlertEntity(
  type: AlertType.paidNotDelivered,
  saleId: 81,
  message: 'Pago de \$20 sin entregar',
);
const _low2 = AlertEntity(type: AlertType.lowStock, laneId: 2, message: 'Carril 2: quedan 2');

Future<List<String>> _announcementsAfter(List<Object> responses) async {
  final vm = DashboardViewModel(
    getTodaySummary: GetTodaySummaryUseCase(_ScriptedRepo(responses)),
    clock: () => DateTime(2026, 12, 8, 13, 4),
  );
  final heard = <String>[];
  final sub = vm.announcements.listen(heard.add);
  final rounds = responses.length;
  for (var i = 0; i < rounds; i++) {
    await vm.refresh();
  }
  await Future<void>.delayed(Duration.zero);
  await sub.cancel();
  vm.dispose();
  return heard;
}

void main() {
  setUpAll(() => initializeDateFormatting('es_MX'));

  test('perder y recuperar la conexión se anuncia una vez cada uno', () async {
    final heard = await _announcementsAfter([
      _summary(),
      const ServerFailure('x'),
      const ServerFailure('x'),
      _summary(),
    ]);
    expect(heard, ['Sin conexión, mostrando datos de 13:04', 'Conexión restablecida']);
  });

  test('una alerta urgente nueva se anuncia una sola vez; las de stock no', () async {
    final heard = await _announcementsAfter([
      _summary(),
      _summary(alerts: [_paid81, _low2]),
      _summary(alerts: [_paid81, _low2]),
    ]);
    expect(heard, ['Alerta: Pago de \$20 sin entregar']);
  });

  test('el cambio de máquina en línea a desconectada se anuncia', () async {
    final heard = await _announcementsAfter([_summary(), _summary(online: false), _summary()]);
    expect(heard, ['Máquina desconectada', 'Máquina en línea']);
  });

  testWidgets('al guardar con un error, el foco va al primer campo inválido', (tester) async {
    const lane = LaneEntity(
      id: 1,
      number: 1,
      productName: 'Gomitas',
      price: 15,
      stock: 5,
      capacity: 10,
      lowStockThreshold: 2,
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: EditLaneDialog(lane: lane)),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, '');
    await tester.tap(find.byType(TextFormField).last);
    await tester.pump();
    await tester.tap(find.text('Guardar'));
    await tester.pump();

    final nameField = tester.widget<EditableText>(
      find.descendant(of: find.byType(TextFormField).first, matching: find.byType(EditableText)),
    );
    expect(nameField.focusNode.hasFocus, isTrue);
    expect(find.text('Ingresa el nombre'), findsOneWidget);
  });
}
