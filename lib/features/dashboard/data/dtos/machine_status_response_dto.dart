import '../../../../core/utils/json_reader.dart';
import '../../domain/entities/machine_status_entity.dart';

class MachineStatusResponseDto {
  final bool online;
  final DateTime? lastSeenAt;

  const MachineStatusResponseDto({required this.online, this.lastSeenAt});

  factory MachineStatusResponseDto.fromJson(Map<String, dynamic> json) => MachineStatusResponseDto(
        online: json['online'] as bool? ?? false,
        lastSeenAt: JsonReader.toLocalDateOrNull(json['lastSeenAt']),
      );

  MachineStatusEntity toEntity() => MachineStatusEntity(online: online, lastSeenAt: lastSeenAt);
}
