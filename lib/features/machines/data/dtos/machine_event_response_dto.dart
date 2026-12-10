import '../../../../core/utils/json_reader.dart';
import '../../domain/entities/machine_event_entity.dart';

class MachineEventResponseDto {
  const MachineEventResponseDto(this._entity);

  factory MachineEventResponseDto.fromJson(Map<String, dynamic> json) => MachineEventResponseDto(
    MachineEventEntity(
      id: json['id'] as int,
      type: json['type'] as String,
      message: json['message'] as String?,
      createdAt: JsonReader.toDate(json['createdAt']),
    ),
  );

  final MachineEventEntity _entity;

  MachineEventEntity toEntity() => _entity;
}
