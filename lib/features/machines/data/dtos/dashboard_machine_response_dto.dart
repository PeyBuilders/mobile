import '../../../../core/utils/geo_point.dart';
import '../../domain/entities/dashboard_machine_entity.dart';

class DashboardMachineResponseDto {
  const DashboardMachineResponseDto({
    required this.id,
    required this.name,
    required this.role,
    this.locationName,
    this.location,
    this.online,
  });

  factory DashboardMachineResponseDto.fromJson(Map<String, dynamic> json) =>
      DashboardMachineResponseDto(
        id: json['id'] as int,
        name: json['name'] as String,
        role: json['role'] as String,
        locationName: json['locationName'] as String?,
        location: GeoPoint.fromJson(json['latitude'], json['longitude']),
        online: json['online'] as bool?,
      );

  final int id;
  final String name;
  final String role;
  final String? locationName;
  final GeoPoint? location;
  final bool? online;

  /// Cualquier rol distinto de `OWNER` es de solo lectura.
  DashboardMachineEntity toEntity() => DashboardMachineEntity(
    id: id,
    name: name,
    isOwner: role == 'OWNER',
    locationName: locationName,
    location: location,
    online: online,
  );
}
