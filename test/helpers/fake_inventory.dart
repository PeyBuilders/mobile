import 'package:pey_app/core/errors/api_failure.dart';
import 'package:pey_app/core/utils/money.dart';
import 'package:pey_app/features/inventory/domain/entities/lane_stock_entity.dart';
import 'package:pey_app/features/inventory/domain/entities/movement_type.dart';
import 'package:pey_app/features/inventory/domain/entities/stock_movement_entity.dart';
import 'package:pey_app/features/inventory/domain/entities/stock_status.dart';
import 'package:pey_app/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:pey_app/features/inventory/domain/repositories/lane_repository.dart';
import 'package:pey_app/features/inventory/domain/usecases/assign_lane_product_usecase.dart';
import 'package:pey_app/features/inventory/domain/usecases/clear_lane_product_usecase.dart';
import 'package:pey_app/features/inventory/domain/usecases/create_lane_usecase.dart';
import 'package:pey_app/features/inventory/domain/usecases/delete_lane_usecase.dart';
import 'package:pey_app/features/inventory/domain/usecases/get_stock_usecase.dart';
import 'package:pey_app/features/inventory/domain/usecases/record_movement_usecase.dart';
import 'package:pey_app/features/inventory/domain/usecases/set_lane_enabled_usecase.dart';
import 'package:pey_app/features/inventory/domain/usecases/update_lane_usecase.dart';
import 'package:pey_app/features/inventory/presentation/viewmodels/inventory_view_model.dart';
import 'package:pey_app/features/products/domain/entities/product_entity.dart';
import 'package:pey_app/features/products/domain/repositories/product_repository.dart';
import 'package:pey_app/features/products/domain/usecases/get_products_usecase.dart';

class FakeInventoryRepository implements InventoryRepository, LaneRepository {
  bool offline = false;
  ApiFailure? saveError;
  int movements = 0;

  @override
  Future<List<LaneStockEntity>> getStock(int machineId) async {
    if (offline) throw const ApiFailure('Sin conexión');
    return const [
      LaneStockEntity(
        laneId: 1,
        laneNumber: 1,
        productId: 1,
        productName: 'Gomitas',
        price: Money(1500),
        capacity: 10,
        lowStockThreshold: 2,
        enabled: true,
        stock: 2,
        reserved: 1,
        available: 1,
        status: StockStatus.low,
      ),
    ];
  }

  @override
  Future<void> recordMovement(
    int machineId,
    int laneId,
    MovementType type,
    int quantity,
    String reason,
  ) async {
    if (saveError != null) throw saveError!;
    movements++;
  }

  @override
  Future<List<StockMovementEntity>> getMovements(int machineId, int laneId) async => const [];

  @override
  Future<void> createLane(int machineId, int laneNumber, int capacity, int threshold) async {}

  @override
  Future<void> updateLane(int machineId, int laneId, int capacity, int threshold) async {}

  @override
  Future<void> assignProduct(int machineId, int laneId, int productId, Money price) async {}

  @override
  Future<void> clearProduct(int machineId, int laneId) async {}

  @override
  Future<void> setLaneEnabled(int machineId, int laneId, bool enabled) async {}

  @override
  Future<void> deleteLane(int machineId, int laneId) async {}
}

class FakeProductRepository implements ProductRepository {
  @override
  Future<List<ProductEntity>> getProducts() async => const [];

  @override
  Future<void> saveProduct(Map<String, String> values, {int? id}) async {}

  @override
  Future<void> setProductActive(int id, bool active) async {}

  @override
  Future<void> deleteProduct(int id) async {}
}

InventoryViewModel inventoryViewModel(FakeInventoryRepository repo) => InventoryViewModel(
  machineId: 1,
  getStock: GetStockUseCase(repo),
  recordMovement: RecordMovementUseCase(repo),
  createLane: CreateLaneUseCase(repo),
  updateLane: UpdateLaneUseCase(repo),
  assignProduct: AssignLaneProductUseCase(repo),
  clearProduct: ClearLaneProductUseCase(repo),
  setLaneEnabled: SetLaneEnabledUseCase(repo),
  deleteLane: DeleteLaneUseCase(repo),
  getProducts: GetProductsUseCase(FakeProductRepository()),
);
