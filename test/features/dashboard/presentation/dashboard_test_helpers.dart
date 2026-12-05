import 'package:pey_app/core/errors/failures.dart';
import 'package:pey_app/features/dashboard/domain/entities/alert_entity.dart';
import 'package:pey_app/features/dashboard/domain/entities/alert_type.dart';
import 'package:pey_app/features/dashboard/domain/entities/dashboard_summary_entity.dart';
import 'package:pey_app/features/dashboard/domain/entities/machine_status_entity.dart';
import 'package:pey_app/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:pey_app/features/sales/domain/entities/sale_entity.dart';
import 'package:pey_app/features/sales/domain/entities/sale_status.dart';

DashboardSummaryEntity sampleSummary() => DashboardSummaryEntity(
      date: DateTime(2026, 12, 8),
      revenue: 345,
      salesCount: 23,
      yesterdayRevenue: 270,
      yesterdaySalesCount: 18,
      machine: MachineStatusEntity(online: true, lastSeenAt: DateTime(2026, 12, 8, 13, 4)),
      alerts: const [
        AlertEntity(type: AlertType.lowStock, laneId: 2, message: 'Carril 2: quedan 2'),
        AlertEntity(type: AlertType.paidNotDelivered, saleId: 81, message: 'Pago de \$20 sin entregar'),
      ],
      recentSales: [
        SaleEntity(
          id: 81,
          laneId: 2,
          productName: 'Papas',
          amount: 20,
          status: SaleStatus.failed,
          createdAt: DateTime(2026, 12, 8, 13, 1),
        ),
      ],
    );

class FakeDashboardRepository implements DashboardRepository {
  FakeDashboardRepository({this.fail = false});

  bool fail;
  int calls = 0;

  @override
  Future<DashboardSummaryEntity> getTodaySummary() async {
    calls++;
    if (fail) throw const ServerFailure('Sin conexión');
    return sampleSummary();
  }
}
