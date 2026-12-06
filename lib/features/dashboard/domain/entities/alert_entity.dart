import 'alert_type.dart';

class AlertEntity {
  final AlertType type;
  final String message;
  final int? laneId;
  final int? saleId;

  const AlertEntity({required this.type, required this.message, this.laneId, this.saleId});
}
