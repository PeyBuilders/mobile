import '../dtos/daily_sales_response_dto.dart';

abstract class DashboardRemoteDatasource {
  Future<DailySalesResponseDto> getDailySales(int machineId, String date);
}
