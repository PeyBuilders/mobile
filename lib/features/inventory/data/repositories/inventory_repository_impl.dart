import '../../domain/entities/lane_stock_entity.dart';
import '../../domain/entities/movement_type.dart';
import '../../domain/entities/stock_movement_entity.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/inventory_remote_datasource.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  InventoryRepositoryImpl(this._datasource);

  final InventoryRemoteDatasource _datasource;

  @override
  Future<List<LaneStockEntity>> getStock(int machineId) async =>
      (await _datasource.getStock(machineId)).map((dto) => dto.toEntity()).toList();

  @override
  Future<void> recordMovement(
    int machineId,
    int laneId,
    MovementType type,
    int quantity,
    String reason,
  ) => _datasource.recordMovement(machineId, laneId, type, quantity, reason);

  @override
  Future<List<StockMovementEntity>> getMovements(int machineId, int laneId) async =>
      (await _datasource.getMovements(machineId, laneId)).map((dto) => dto.toEntity()).toList();
}
