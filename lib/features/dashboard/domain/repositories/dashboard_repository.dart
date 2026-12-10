import '../entities/daily_sales_entity.dart';

abstract class DashboardRepository {
  Future<DailySalesEntity> getDailySales(int machineId, String date);
}
