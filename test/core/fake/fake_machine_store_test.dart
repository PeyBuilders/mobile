import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/core/fake/fake_machine_store.dart';

final _now = DateTime(2026, 12, 8, 13, 0);

FakeMachineStore _store({double saleProbability = 0}) => FakeMachineStore(
      random: Random(1),
      now: () => _now,
      saleProbability: saleProbability,
    );

List<Map<String, dynamic>> _alerts(Map<String, dynamic> summary) =>
    (summary['alerts'] as List).cast<Map<String, dynamic>>();

void main() {
  test('estado inicial tiene alerta LOW_STOCK del carril 2 y una PAID_NOT_DELIVERED', () {
    final alerts = _alerts(_store().todaySummary());

    expect(
      alerts.where((a) => a['type'] == 'LOW_STOCK').map((a) => a['laneId']),
      [2],
    );
    expect(alerts.where((a) => a['type'] == 'PAID_NOT_DELIVERED'), hasLength(1));
  });

  test('resolveSale quita la alerta PAID_NOT_DELIVERED', () {
    final store = _store();
    final alert = _alerts(store.todaySummary())
        .firstWhere((a) => a['type'] == 'PAID_NOT_DELIVERED');

    final sale = store.resolveSale(alert['saleId'] as int);

    expect(sale['resolvedAt'], isNotNull);
    expect(
      _alerts(store.todaySummary()).where((a) => a['type'] == 'PAID_NOT_DELIVERED'),
      isEmpty,
    );
  });

  test('restock fuera de 0..capacity lanza ArgumentError', () {
    final store = _store();
    expect(() => store.restock(1, -1), throwsArgumentError);
    expect(() => store.restock(1, 11), throwsArgumentError);
    expect(store.restock(1, 10)['stock'], 10);
  });

  test('tick nunca vende de un carril vacío', () {
    final store = _store(saleProbability: 1);
    for (final lane in store.lanes()) {
      store.restock(lane['id'] as int, 0);
    }
    final before = store.sales(_now).length;

    for (var i = 0; i < 200; i++) {
      store.tick();
    }

    expect(store.sales(_now).length, before);
    expect(store.lanes().every((l) => l['stock'] == 0), isTrue);
  });

  test('tick vende y baja existencias del carril', () {
    final store = _store(saleProbability: 1);
    final stockBefore = store.lanes().fold<int>(0, (s, l) => s + (l['stock'] as int));
    final salesBefore = store.sales(_now).length;

    store.tick();

    final stockAfter = store.lanes().fold<int>(0, (s, l) => s + (l['stock'] as int));
    expect(stockAfter, lessThan(stockBefore));
    expect(store.sales(_now).length, greaterThan(salesBefore));
  });

  test('ingresos de hoy suman las ventas pagadas', () {
    final summary = _store().todaySummary();
    expect(summary['revenue'], greaterThan(0));
    expect(summary['yesterdaySalesCount'], greaterThan(0));
    expect((summary['recentSales'] as List).length, 5);
  });
}
