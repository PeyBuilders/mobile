import '../../../machines/domain/entities/machine_entity.dart';
import '../../../sales/domain/entities/sale_entity.dart';
import '../../domain/entities/daily_sales_entity.dart';

/// Lo que muestra la pestaña Hoy. [machine] es `null` en modo solo lectura.
class DashboardSnapshot {
  const DashboardSnapshot({required this.today, required this.recentSales, this.machine});

  final DailySalesEntity today;
  final List<SaleEntity> recentSales;
  final MachineEntity? machine;
}
