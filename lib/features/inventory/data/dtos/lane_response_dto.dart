import '../../../../core/utils/json_reader.dart';
import '../../domain/entities/lane_entity.dart';

class LaneResponseDto {
  final int id;
  final int number;
  final String productName;
  final double price;
  final int stock;
  final int capacity;
  final int lowStockThreshold;

  const LaneResponseDto({
    required this.id,
    required this.number,
    required this.productName,
    required this.price,
    required this.stock,
    required this.capacity,
    required this.lowStockThreshold,
  });

  factory LaneResponseDto.fromJson(Map<String, dynamic> json) => LaneResponseDto(
        id: json['id'] as int,
        number: json['number'] as int,
        productName: json['productName'] as String,
        price: JsonReader.toDouble(json['price']),
        stock: json['stock'] as int,
        capacity: json['capacity'] as int,
        lowStockThreshold: json['lowStockThreshold'] as int,
      );

  LaneEntity toEntity() => LaneEntity(
        id: id,
        number: number,
        productName: productName,
        price: price,
        stock: stock,
        capacity: capacity,
        lowStockThreshold: lowStockThreshold,
      );
}
