class MachineEventEntity {
  const MachineEventEntity({
    required this.id,
    required this.type,
    this.message,
    required this.createdAt,
  });

  final int id;
  final String type;
  final String? message;
  final DateTime createdAt;
}
