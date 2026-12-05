import '../../domain/entities/lane_entity.dart';
import '../../domain/repositories/inventory_repository.dart';
import '../datasources/inventory_remote_datasource.dart';
import '../dtos/restock_request_dto.dart';
import '../dtos/update_lane_request_dto.dart';

class InventoryRepositoryImpl implements InventoryRepository {
  final InventoryRemoteDatasource _datasource;
  InventoryRepositoryImpl(this._datasource);

  @override
  Future<List<LaneEntity>> getLanes() async =>
      (await _datasource.getLanes()).map((dto) => dto.toEntity()).toList();

  @override
  Future<LaneEntity> restock(int laneId, int stock) async =>
      (await _datasource.restock(laneId, RestockRequestDto(stock: stock))).toEntity();

  @override
  Future<LaneEntity> updateLane(int laneId, {required String productName, required double price}) async =>
      (await _datasource.updateLane(
        laneId,
        UpdateLaneRequestDto(productName: productName, price: price),
      ))
          .toEntity();
}
