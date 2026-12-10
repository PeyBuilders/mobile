import '../entities/lane_stock_entity.dart';
import '../entities/movement_type.dart';
import '../entities/stock_movement_entity.dart';

abstract class InventoryRepository {
  Future<List<LaneStockEntity>> getStock(int machineId);
  Future<void> recordMovement(
    int machineId,
    int laneId,
    MovementType type,
    int quantity,
    String reason,
  );
  Future<List<StockMovementEntity>> getMovements(int machineId, int laneId);
}
