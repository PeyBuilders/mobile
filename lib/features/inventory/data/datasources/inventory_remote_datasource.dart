import '../dtos/lane_response_dto.dart';
import '../dtos/restock_request_dto.dart';
import '../dtos/update_lane_request_dto.dart';

abstract class InventoryRemoteDatasource {
  Future<List<LaneResponseDto>> getLanes();
  Future<LaneResponseDto> restock(int laneId, RestockRequestDto request);
  Future<LaneResponseDto> updateLane(int laneId, UpdateLaneRequestDto request);
}
