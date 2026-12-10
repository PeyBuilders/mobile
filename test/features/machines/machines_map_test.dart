import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pey_app/core/utils/geo_point.dart';
import 'package:pey_app/features/machines/data/dtos/dashboard_machine_response_dto.dart';
import 'package:pey_app/features/machines/domain/entities/dashboard_machine_entity.dart';
import 'package:pey_app/features/machines/presentation/components/machine_pin.dart';
import 'package:pey_app/features/machines/presentation/components/machines_map.dart';

import '../../helpers/fake_tile_provider.dart';

Widget _map(List<DashboardMachineEntity> machines, void Function(int) onSelect) => MaterialApp(
  home: Scaffold(
    body: MachinesMap(
      machines: machines,
      selectedId: 1,
      onSelect: onSelect,
      tileProvider: FakeTileProvider(),
    ),
  ),
);

void main() {
  test('las coordenadas son opcionales: el API actual no las manda', () {
    final json = {'id': 1, 'name': 'M1', 'role': 'OWNER'};
    expect(DashboardMachineResponseDto.fromJson(json).location, isNull);
    expect(
      DashboardMachineResponseDto.fromJson({...json, 'latitude': 16.75, 'longitude': -93}).location,
      const GeoPoint(16.75, -93),
    );
  });

  testWidgets('marca solo las máquinas ubicadas y tocar una la elige', (tester) async {
    int? chosen;
    await tester.pumpWidget(
      _map(const [
        DashboardMachineEntity(id: 1, name: 'A', isOwner: true, location: GeoPoint(19.43, -99.13)),
        DashboardMachineEntity(id: 2, name: 'B', isOwner: true, location: GeoPoint(19.44, -99.14)),
        DashboardMachineEntity(id: 3, name: 'C', isOwner: true),
      ], (id) => chosen = id),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(MachinePin.icon), findsNWidgets(2));
    await tester.tap(find.byTooltip('B'));
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(chosen, 2);
  });

  testWidgets('sin ubicaciones explica cómo agregarlas', (tester) async {
    await tester.pumpWidget(
      _map(const [DashboardMachineEntity(id: 1, name: 'A', isOwner: true)], (_) {}),
    );

    expect(find.text('Sin máquinas en el mapa'), findsOneWidget);
    expect(find.text('Ubícalas desde Más → Máquinas'), findsOneWidget);
  });
}
