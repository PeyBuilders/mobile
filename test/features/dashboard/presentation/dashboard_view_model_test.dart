import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/core/shared/viewmodels/load_status.dart';
import 'package:pey_app/features/dashboard/domain/usecases/get_today_summary_usecase.dart';
import 'package:pey_app/features/dashboard/presentation/viewmodels/dashboard_view_model.dart';

import 'dashboard_test_helpers.dart';

DashboardViewModel _vm(FakeDashboardRepository repo) => DashboardViewModel(
      getTodaySummary: GetTodaySummaryUseCase(repo),
      clock: () => DateTime(2026, 12, 8, 13, 4),
    );

void main() {
  test('primera carga: initial → loading → loaded', () async {
    final vm = _vm(FakeDashboardRepository());
    final seen = <LoadStatus>[];
    vm.addListener(() => seen.add(vm.status));

    expect(vm.status, LoadStatus.initial);
    await vm.refresh();

    expect(seen, [LoadStatus.loading, LoadStatus.loaded]);
    expect(vm.summary?.salesCount, 23);
    expect(vm.lastUpdated, DateTime(2026, 12, 8, 13, 4));
  });

  test('error con datos previos mantiene summary y marca isStale', () async {
    final repo = FakeDashboardRepository();
    final vm = _vm(repo);
    await vm.refresh();

    repo.fail = true;
    await vm.refresh();

    expect(vm.status, LoadStatus.loaded);
    expect(vm.summary?.revenue, 345);
    expect(vm.isStale, isTrue);
  });

  test('error sin datos → error con mensaje', () async {
    final vm = _vm(FakeDashboardRepository(fail: true));
    await vm.refresh();

    expect(vm.status, LoadStatus.error);
    expect(vm.errorMessage, 'Sin conexión');
  });

  test('una consulta exitosa quita isStale', () async {
    final repo = FakeDashboardRepository();
    final vm = _vm(repo);
    await vm.refresh();
    repo.fail = true;
    await vm.refresh();
    repo.fail = false;
    await vm.refresh();

    expect(vm.isStale, isFalse);
  });
}
