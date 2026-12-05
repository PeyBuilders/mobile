import 'sale_status.dart';

class SaleEntity {
  final int id;
  final int laneId;
  final String productName;
  final double amount;
  final SaleStatus status;
  final DateTime createdAt;
  final DateTime? paidAt;
  final DateTime? deliveredAt;
  final DateTime? resolvedAt;
  final String? codiReference;

  const SaleEntity({
    required this.id,
    required this.laneId,
    required this.productName,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.paidAt,
    this.deliveredAt,
    this.resolvedAt,
    this.codiReference,
  });

  /// El cliente pagó (aunque el producto no se haya entregado).
  bool get isCollected =>
      status == SaleStatus.paid || status == SaleStatus.delivered || status == SaleStatus.failed;

  /// Pago cobrado sin producto entregado que el dueño no ha atendido.
  bool get needsAttention => status == SaleStatus.failed && resolvedAt == null;
}
