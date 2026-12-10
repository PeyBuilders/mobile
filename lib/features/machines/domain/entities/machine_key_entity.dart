/// Clave del ESP32: el API la entrega una sola vez.
class MachineKeyEntity {
  const MachineKeyEntity({required this.machineName, required this.apiKey});

  final String machineName;
  final String apiKey;
}
