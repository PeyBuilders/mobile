import '../../../../core/utils/json_reader.dart';
import '../../domain/entities/machine_viewer_entity.dart';

class MachineViewerResponseDto {
  const MachineViewerResponseDto(this._entity);

  factory MachineViewerResponseDto.fromJson(Map<String, dynamic> json) => MachineViewerResponseDto(
    MachineViewerEntity(
      userId: json['userId'] as int,
      email: json['email'] as String,
      createdAt: JsonReader.toDate(json['createdAt']),
    ),
  );

  final MachineViewerEntity _entity;

  MachineViewerEntity toEntity() => _entity;
}
