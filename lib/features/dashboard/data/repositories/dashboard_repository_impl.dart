import '../../domain/entities/dashboard_summary_entity.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../datasources/dashboard_remote_datasource.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDatasource _datasource;
  DashboardRepositoryImpl(this._datasource);

  @override
  Future<DashboardSummaryEntity> getTodaySummary() async =>
      (await _datasource.getTodaySummary()).toEntity();
}
