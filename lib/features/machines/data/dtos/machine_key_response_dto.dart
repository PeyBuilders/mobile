import '../../domain/entities/machine_key_entity.dart';

class MachineKeyResponseDto {
  const MachineKeyResponseDto({required this.machineName, required this.apiKey});

  factory MachineKeyResponseDto.fromJson(Map<String, dynamic> json) => MachineKeyResponseDto(
    machineName: (json['machine'] as Map<String, dynamic>)['name'] as String,
    apiKey: json['apiKey'] as String,
  );

  final String machineName;
  final String apiKey;

  MachineKeyEntity toEntity() => MachineKeyEntity(machineName: machineName, apiKey: apiKey);
}
