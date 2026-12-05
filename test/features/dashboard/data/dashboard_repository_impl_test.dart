import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/core/fake/fake_machine_store.dart';
import 'package:pey_app/features/dashboard/data/datasources/dashboard_fake_datasource_impl.dart';
import 'package:pey_app/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:pey_app/features/dashboard/domain/entities/alert_type.dart';

void main() {
  test('el resumen del simulador llega como entidad con alertas', () async {
    final store = FakeMachineStore(random: Random(1), saleProbability: 0);
    final summary = await DashboardRepositoryImpl(DashboardFakeDatasourceImpl(store))
        .getTodaySummary();

    expect(summary.alerts.map((a) => a.type), contains(AlertType.paidNotDelivered));
    expect(summary.machine.online, isTrue);
    expect(summary.recentSales, isNotEmpty);
  });
}
