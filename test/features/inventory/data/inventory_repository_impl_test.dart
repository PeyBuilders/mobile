import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/features/inventory/data/datasources/inventory_remote_datasource.dart';
import 'package:pey_app/features/inventory/data/dtos/lane_response_dto.dart';
import 'package:pey_app/features/inventory/data/dtos/restock_request_dto.dart';
import 'package:pey_app/features/inventory/data/dtos/update_lane_request_dto.dart';
import 'package:pey_app/features/inventory/data/repositories/inventory_repository_impl.dart';

LaneResponseDto _lane({int stock = 6, String name = 'Gomitas', double price = 15}) =>
    LaneResponseDto(
      id: 1,
      number: 1,
      productName: name,
      price: price,
      stock: stock,
      capacity: 10,
      lowStockThreshold: 2,
    );

class _FakeDatasource implements InventoryRemoteDatasource {
  RestockRequestDto? lastRestock;
  UpdateLaneRequestDto? lastUpdate;

  @override
  Future<List<LaneResponseDto>> getLanes() async => [_lane()];

  @override
  Future<LaneResponseDto> restock(int laneId, RestockRequestDto request) async {
    lastRestock = request;
    return _lane(stock: request.stock);
  }

  @override
  Future<LaneResponseDto> updateLane(int laneId, UpdateLaneRequestDto request) async {
    lastUpdate = request;
    return _lane(name: request.productName, price: request.price);
  }
}

void main() {
  test('restock envía el stock y devuelve el carril actualizado', () async {
    final ds = _FakeDatasource();
    final lane = await InventoryRepositoryImpl(ds).restock(1, 10);
    expect(ds.lastRestock?.stock, 10);
    expect(lane.stock, 10);
  });

  test('updateLane envía nombre y precio', () async {
    final ds = _FakeDatasource();
    final lane = await InventoryRepositoryImpl(ds)
        .updateLane(1, productName: 'Chicles', price: 12.5);
    expect(ds.lastUpdate?.toJson(), {'productName': 'Chicles', 'price': 12.5});
    expect(lane.productName, 'Chicles');
  });
}
