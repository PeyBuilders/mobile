import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/features/inventory/data/dtos/lane_response_dto.dart';
import 'package:pey_app/features/inventory/data/dtos/restock_request_dto.dart';
import 'package:pey_app/features/inventory/data/dtos/update_lane_request_dto.dart';

LaneResponseDto _lane(int stock) => LaneResponseDto.fromJson({
      'id': 2,
      'number': 2,
      'productName': 'Papas',
      'price': 20,
      'stock': stock,
      'capacity': 10,
      'lowStockThreshold': 2,
    });

void main() {
  test('LaneEntity.isLow con stock 2 y umbral 2 es true; con 0 es false e isEmpty true', () {
    expect(_lane(2).toEntity().isLow, isTrue);
    expect(_lane(3).toEntity().isLow, isFalse);
    final empty = _lane(0).toEntity();
    expect(empty.isLow, isFalse);
    expect(empty.isEmpty, isTrue);
    expect(empty.price, 20.0);
  });

  test('RestockRequestDto.toJson == {"stock": 10}', () {
    expect(const RestockRequestDto(stock: 10).toJson(), {'stock': 10});
  });

  test('UpdateLaneRequestDto.toJson == {"productName": "Gomitas", "price": 15.0}', () {
    expect(
      const UpdateLaneRequestDto(productName: 'Gomitas', price: 15.0).toJson(),
      {'productName': 'Gomitas', 'price': 15.0},
    );
  });
}
