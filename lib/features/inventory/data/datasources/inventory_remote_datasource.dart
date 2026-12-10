import '../../domain/entities/movement_type.dart';
import '../dtos/lane_stock_response_dto.dart';
import '../dtos/stock_movement_response_dto.dart';

abstract class InventoryRemoteDatasource {
  Future<List<LaneStockResponseDto>> getStock(int machineId);
  Future<void> recordMovement(
    int machineId,
    int laneId,
    MovementType type,
    int quantity,
    String reason,
  );
  Future<List<StockMovementResponseDto>> getMovements(int machineId, int laneId);
}
