import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../domain/entities/dashboard_summary_entity.dart';
import '../../domain/usecases/get_today_summary_usecase.dart';

class DashboardViewModel extends PollingViewModel<DashboardSummaryEntity> {
  DashboardViewModel({
    required GetTodaySummaryUseCase getTodaySummary,
    super.interval,
    super.clock,
  }) : _getTodaySummary = getTodaySummary;

  final GetTodaySummaryUseCase _getTodaySummary;

  DashboardSummaryEntity? get summary => data;

  @override
  Future<DashboardSummaryEntity> fetch() => _getTodaySummary();
}
