import '../dtos/dashboard_summary_response_dto.dart';

abstract class DashboardRemoteDatasource {
  Future<DashboardSummaryResponseDto> getTodaySummary();
}
