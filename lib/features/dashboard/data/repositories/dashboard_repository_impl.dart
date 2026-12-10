import '../../domain/entities/daily_sales_entity.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._datasource);

  final DashboardRemoteDatasource _datasource;

  @override
  Future<DailySalesEntity> getDailySales(int machineId, String date) async =>
      (await _datasource.getDailySales(machineId, date)).toEntity();
}
