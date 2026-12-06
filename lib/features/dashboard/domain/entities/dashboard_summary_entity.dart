import '../../../sales/domain/entities/sale_entity.dart';
import 'alert_entity.dart';
import 'machine_status_entity.dart';

class DashboardSummaryEntity {
  final DateTime date;
  final double revenue;
  final int salesCount;
  final double yesterdayRevenue;
  final int yesterdaySalesCount;
  final MachineStatusEntity machine;
  final List<AlertEntity> alerts;
  final List<SaleEntity> recentSales;

  const DashboardSummaryEntity({
    required this.date,
    required this.revenue,
    required this.salesCount,
    required this.yesterdayRevenue,
    required this.yesterdaySalesCount,
    required this.machine,
    required this.alerts,
    required this.recentSales,
  });
}
