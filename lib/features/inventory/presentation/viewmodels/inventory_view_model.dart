import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/lane_stock_entity.dart';
import '../../domain/entities/movement_type.dart';
import '../../domain/entities/stock_status.dart';
import '../../domain/usecases/get_stock_usecase.dart';
import '../../domain/usecases/record_movement_usecase.dart';
import '../../domain/usecases/create_lane_usecase.dart';
import '../../domain/usecases/update_lane_usecase.dart';
import '../../domain/usecases/assign_lane_product_usecase.dart';
import '../../domain/usecases/clear_lane_product_usecase.dart';
import '../../domain/usecases/set_lane_enabled_usecase.dart';
import '../../domain/usecases/delete_lane_usecase.dart';
import '../../../products/domain/entities/product_entity.dart';
import '../../../products/domain/usecases/get_products_usecase.dart';

class InventoryViewModel extends PollingViewModel<List<LaneStockEntity>> {
  InventoryViewModel({
    required this.machineId,
    required GetStockUseCase getStock,
    required RecordMovementUseCase recordMovement,
    required CreateLaneUseCase createLane,
    required UpdateLaneUseCase updateLane,
    required AssignLaneProductUseCase assignProduct,
    required ClearLaneProductUseCase clearProduct,
    required SetLaneEnabledUseCase setLaneEnabled,
    required DeleteLaneUseCase deleteLane,
    required GetProductsUseCase getProducts,
    super.interval,
  }) : _getStock = getStock,
       _recordMovement = recordMovement,
       _createLane = createLane,
       _updateLane = updateLane,
       _assignProduct = assignProduct,
       _clearProduct = clearProduct,
       _setLaneEnabled = setLaneEnabled,
       _deleteLane = deleteLane,
       _getProducts = getProducts;

  final int machineId;
  final GetStockUseCase _getStock;
  final RecordMovementUseCase _recordMovement;
  final CreateLaneUseCase _createLane;
  final UpdateLaneUseCase _updateLane;
  final AssignLaneProductUseCase _assignProduct;
  final ClearLaneProductUseCase _clearProduct;
  final SetLaneEnabledUseCase _setLaneEnabled;
  final DeleteLaneUseCase _deleteLane;
  final GetProductsUseCase _getProducts;

  @override
  Future<List<LaneStockEntity>> fetch() => _getStock(machineId);

  @override
  void didLoad(List<LaneStockEntity>? previous, List<LaneStockEntity> current) {
    if (previous == null) return;
    final before = {for (final lane in previous) lane.laneId: lane.status};
    for (final lane in current) {
      if (lane.status == before[lane.laneId] || lane.status == StockStatus.ok) continue;
      announce(
        lane.status == StockStatus.empty
            ? 'Carril ${lane.laneNumber} vacío'
            : 'Carril ${lane.laneNumber} con pocas piezas',
      );
    }
  }

  /// Productos activos para asignar a un carril; `null` si no se pudieron leer.
  Future<List<ProductEntity>?> loadProducts() async {
    try {
      return (await _getProducts()).where((p) => p.active).toList();
    } catch (_) {
      return null;
    }
  }

  Future<bool> recordMovement(int laneId, MovementType type, int quantity, String reason) =>
      submit(() => _recordMovement(machineId, laneId, type, quantity, reason));

  Future<bool> createLane(int number, int capacity, int threshold) =>
      submit(() => _createLane(machineId, number, capacity, threshold));

  Future<bool> updateLane(int laneId, int capacity, int threshold) =>
      submit(() => _updateLane(machineId, laneId, capacity, threshold));

  Future<bool> assignProduct(int laneId, int productId, Money price) =>
      submit(() => _assignProduct(machineId, laneId, productId, price));

  Future<bool> clearProduct(int laneId) => submit(() => _clearProduct(machineId, laneId));

  Future<bool> setEnabled(int laneId, bool enabled) =>
      submit(() => _setLaneEnabled(machineId, laneId, enabled));

  Future<bool> deleteLane(int laneId) => submit(() => _deleteLane(machineId, laneId));
}
