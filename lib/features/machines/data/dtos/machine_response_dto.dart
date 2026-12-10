import '../../../../core/utils/json_reader.dart';
import '../../../../core/utils/geo_point.dart';
import '../../domain/entities/machine_entity.dart';

class MachineResponseDto {
  const MachineResponseDto(this._entity);

  factory MachineResponseDto.fromJson(Map<String, dynamic> json) => MachineResponseDto(
    MachineEntity(
      id: json['id'] as int,
      name: json['name'] as String,
      locationName: json['locationName'] as String?,
      active: json['active'] as bool,
      online: json['online'] as bool,
      firmwareVersion: json['firmwareVersion'] as String?,
      lastSeenAt: JsonReader.toDateOrNull(json['lastSeenAt']),
      location: GeoPoint.fromJson(json['latitude'], json['longitude']),
    ),
  );

  final MachineEntity _entity;

  MachineEntity toEntity() => _entity;
}
