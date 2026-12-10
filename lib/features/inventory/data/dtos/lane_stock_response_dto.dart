import '../../../../core/utils/money.dart';
import '../../domain/entities/lane_stock_entity.dart';
import '../../domain/entities/stock_status.dart';

class LaneStockResponseDto {
  const LaneStockResponseDto(this._entity);

  factory LaneStockResponseDto.fromJson(Map<String, dynamic> json) => LaneStockResponseDto(
    LaneStockEntity(
      laneId: json['laneId'] as int,
      laneNumber: json['laneNumber'] as int,
      productId: json['productId'] as int?,
      productName: json['productName'] as String?,
      price: json['price'] == null ? null : Money.fromJson(json['price']),
      capacity: json['capacity'] as int,
      lowStockThreshold: json['lowStockThreshold'] as int,
      enabled: json['enabled'] as bool,
      stock: json['stock'] as int,
      reserved: json['reserved'] as int,
      available: json['available'] as int,
      status: StockStatus.values.byName((json['status'] as String).toLowerCase()),
    ),
  );

  final LaneStockEntity _entity;

  LaneStockEntity toEntity() => _entity;
}
