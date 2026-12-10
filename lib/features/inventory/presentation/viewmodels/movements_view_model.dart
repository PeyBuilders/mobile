import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../domain/entities/stock_movement_entity.dart';
import '../../domain/usecases/get_movements_usecase.dart';

class MovementsViewModel extends PollingViewModel<List<StockMovementEntity>> {
  MovementsViewModel({
    required GetMovementsUseCase getMovements,
    required this.machineId,
    required this.laneId,
  }) : _getMovements = getMovements;

  final GetMovementsUseCase _getMovements;
  final int machineId;
  final int laneId;

  @override
  Future<List<StockMovementEntity>> fetch() => _getMovements(machineId, laneId);
}
