class MachineStatusEntity {
  final bool online;
  final DateTime? lastSeenAt;

  const MachineStatusEntity({required this.online, this.lastSeenAt});
}
