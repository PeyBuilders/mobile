import '../../../../core/utils/money.dart';

abstract class LaneRemoteDatasource {
  Future<void> createLane(int machineId, int laneNumber, int capacity, int lowStockThreshold);
  Future<void> updateLane(int machineId, int laneId, int capacity, int lowStockThreshold);
  Future<void> assignProduct(int machineId, int laneId, int productId, Money price);
  Future<void> clearProduct(int machineId, int laneId);
  Future<void> setLaneEnabled(int machineId, int laneId, bool enabled);
  Future<void> deleteLane(int machineId, int laneId);
}
