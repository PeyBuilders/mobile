import '../../../../core/utils/money.dart';
import 'stock_status.dart';

class LaneStockEntity {
  const LaneStockEntity({
    required this.laneId,
    required this.laneNumber,
    this.productId,
    this.productName,
    this.price,
    required this.capacity,
    required this.lowStockThreshold,
    required this.enabled,
    required this.stock,
    required this.reserved,
    required this.available,
    required this.status,
  });

  final int laneId;
  final int laneNumber;
  final int? productId;
  final String? productName;
  final Money? price;
  final int capacity;
  final int lowStockThreshold;
  final bool enabled;

  /// Piezas físicas.
  final int stock;

  /// Apartadas por ventas en curso.
  final int reserved;

  /// Lo que se puede vender.
  final int available;

  /// Lo calcula el API.
  final StockStatus status;
}
