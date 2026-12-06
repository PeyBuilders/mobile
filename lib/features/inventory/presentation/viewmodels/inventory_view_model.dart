import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../domain/entities/lane_entity.dart';
import '../../domain/usecases/get_lanes_usecase.dart';
import '../../domain/usecases/restock_lane_usecase.dart';
import '../../domain/usecases/update_lane_usecase.dart';

class InventoryViewModel extends PollingViewModel<List<LaneEntity>> {
  InventoryViewModel({
    required GetLanesUseCase getLanes,
    required RestockLaneUseCase restockLane,
    required UpdateLaneUseCase updateLane,
    super.interval,
    super.clock,
  }) : _getLanes = getLanes,
       _restockLane = restockLane,
       _updateLane = updateLane;

  final GetLanesUseCase _getLanes;
  final RestockLaneUseCase _restockLane;
  final UpdateLaneUseCase _updateLane;

  String? _actionError;
  int? _busyLaneId;

  List<LaneEntity> get lanes => data ?? const [];

  /// Mensaje del último guardado fallido (recargar o editar).
  String? get actionError => _actionError;

  /// Carril que se está guardando; sus botones se deshabilitan.
  int? get busyLaneId => _busyLaneId;

  @override
  Future<List<LaneEntity>> fetch() async {
    final lanes = await _getLanes();
    return [...lanes]..sort((a, b) => a.number.compareTo(b.number));
  }

  Future<bool> restock(int laneId, int stock) => _save(laneId, () => _restockLane(laneId, stock));

  Future<bool> updateLane(int laneId, {required String productName, required double price}) =>
      _save(laneId, () => _updateLane(laneId, productName: productName, price: price));

  Future<bool> _save(int laneId, Future<LaneEntity> Function() action) async {
    if (_busyLaneId != null) return false;
    _actionError = null;
    _busyLaneId = laneId;
    notifyListeners();
    try {
      final updated = await action();
      _busyLaneId = null;
      replaceData([for (final lane in lanes) lane.id == updated.id ? updated : lane]);
      return true;
    } catch (e) {
      _busyLaneId = null;
      _actionError = messageOf(e);
      notifyListeners();
      return false;
    }
  }
}
