import '../../../../core/utils/money.dart';
import '../../domain/repositories/lane_repository.dart';
import '../datasources/lane_remote_datasource.dart';

class LaneRepositoryImpl implements LaneRepository {
  LaneRepositoryImpl(this._datasource);

  final LaneRemoteDatasource _datasource;

  @override
  Future<void> createLane(int machineId, int laneNumber, int capacity, int lowStockThreshold) =>
      _datasource.createLane(machineId, laneNumber, capacity, lowStockThreshold);

  @override
  Future<void> updateLane(int machineId, int laneId, int capacity, int lowStockThreshold) =>
      _datasource.updateLane(machineId, laneId, capacity, lowStockThreshold);

  @override
  Future<void> assignProduct(int machineId, int laneId, int productId, Money price) =>
      _datasource.assignProduct(machineId, laneId, productId, price);

  @override
  Future<void> clearProduct(int machineId, int laneId) =>
      _datasource.clearProduct(machineId, laneId);

  @override
  Future<void> setLaneEnabled(int machineId, int laneId, bool enabled) =>
      _datasource.setLaneEnabled(machineId, laneId, enabled);

  @override
  Future<void> deleteLane(int machineId, int laneId) => _datasource.deleteLane(machineId, laneId);
}
