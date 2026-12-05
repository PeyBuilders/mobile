import '../../../../core/errors/failures.dart';
import '../../../../core/fake/fake_machine_store.dart';
import '../dtos/lane_response_dto.dart';
import '../dtos/restock_request_dto.dart';
import '../dtos/update_lane_request_dto.dart';
import 'inventory_remote_datasource.dart';

class InventoryFakeDatasourceImpl implements InventoryRemoteDatasource {
  final FakeMachineStore _store;
  InventoryFakeDatasourceImpl(this._store);

  @override
  Future<List<LaneResponseDto>> getLanes() async =>
      _store.lanes().map(LaneResponseDto.fromJson).toList();

  @override
  Future<LaneResponseDto> restock(int laneId, RestockRequestDto request) async {
    try {
      return LaneResponseDto.fromJson(_store.restock(laneId, request.stock));
    } on ArgumentError catch (e) {
      throw ServerFailure(e.message.toString());
    }
  }

  @override
  Future<LaneResponseDto> updateLane(int laneId, UpdateLaneRequestDto request) async =>
      LaneResponseDto.fromJson(_store.updateLane(laneId, request.productName, request.price));
}
