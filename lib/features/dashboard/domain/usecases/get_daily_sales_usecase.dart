import '../entities/daily_sales_entity.dart';
import '../repositories/dashboard_repository.dart';

class GetDailySalesUseCase {
  GetDailySalesUseCase(this._repository);

  final DashboardRepository _repository;

  Future<DailySalesEntity> call(int machineId, String date) =>
      _repository.getDailySales(machineId, date);
}
