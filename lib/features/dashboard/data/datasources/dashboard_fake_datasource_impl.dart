import '../../../../core/fake/fake_machine_store.dart';
import '../dtos/dashboard_summary_response_dto.dart';
import 'dashboard_remote_datasource.dart';

class DashboardFakeDatasourceImpl implements DashboardRemoteDatasource {
  final FakeMachineStore _store;
  DashboardFakeDatasourceImpl(this._store);

  @override
  Future<DashboardSummaryResponseDto> getTodaySummary() async =>
      DashboardSummaryResponseDto.fromJson(_store.todaySummary());
}
