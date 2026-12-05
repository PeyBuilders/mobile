class LaneEntity {
  final int id;
  final int number;
  final String productName;
  final double price;
  final int stock;
  final int capacity;
  final int lowStockThreshold;

  const LaneEntity({
    required this.id,
    required this.number,
    required this.productName,
    required this.price,
    required this.stock,
    required this.capacity,
    required this.lowStockThreshold,
  });

  bool get isLow => stock > 0 && stock <= lowStockThreshold;
  bool get isEmpty => stock == 0;
}
