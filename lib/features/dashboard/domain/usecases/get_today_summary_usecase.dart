import '../entities/dashboard_summary_entity.dart';
import '../repositories/dashboard_repository.dart';

class GetTodaySummaryUseCase {
  final DashboardRepository _repository;
  GetTodaySummaryUseCase(this._repository);

  Future<DashboardSummaryEntity> call() => _repository.getTodaySummary();
}
