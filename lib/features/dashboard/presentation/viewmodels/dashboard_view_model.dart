import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../domain/entities/alert_entity.dart';
import '../../domain/entities/alert_type.dart';
import '../../domain/entities/dashboard_summary_entity.dart';
import '../../domain/usecases/get_today_summary_usecase.dart';

class DashboardViewModel extends PollingViewModel<DashboardSummaryEntity> {
  DashboardViewModel({required GetTodaySummaryUseCase getTodaySummary, super.interval, super.clock})
    : _getTodaySummary = getTodaySummary;

  final GetTodaySummaryUseCase _getTodaySummary;

  /// Alertas que no deben pasar inadvertidas: dinero cobrado sin entregar
  /// y máquina desconectada.
  static const Set<AlertType> urgentTypes = {AlertType.paidNotDelivered, AlertType.machineOffline};

  final Set<String> _announcedAlerts = {};

  DashboardSummaryEntity? get summary => data;

  bool get hasUrgentAlerts => summary?.alerts.any((a) => urgentTypes.contains(a.type)) ?? false;

  @override
  Future<DashboardSummaryEntity> fetch() => _getTodaySummary();

  @override
  void didLoad(DashboardSummaryEntity? previous, DashboardSummaryEntity current) {
    final urgent = current.alerts.where((a) => urgentTypes.contains(a.type)).toList();
    for (final alert in urgent) {
      if (_announcedAlerts.add(_keyOf(alert))) announce('Alerta: ${alert.message}');
    }
    _announcedAlerts.retainAll(urgent.map(_keyOf));

    if (previous != null && previous.machine.online != current.machine.online) {
      announce(current.machine.online ? 'Máquina en línea' : 'Máquina desconectada');
    }
  }

  String _keyOf(AlertEntity alert) => '${alert.type.name}:${alert.saleId}:${alert.laneId}';
}
