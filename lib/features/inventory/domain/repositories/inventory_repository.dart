import '../entities/lane_entity.dart';

abstract class InventoryRepository {
  Future<List<LaneEntity>> getLanes();
  Future<LaneEntity> restock(int laneId, int stock);
  Future<LaneEntity> updateLane(int laneId, {required String productName, required double price});
}
