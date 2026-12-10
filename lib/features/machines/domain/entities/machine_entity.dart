import '../../../../core/utils/geo_point.dart';

class MachineEntity {
  const MachineEntity({
    required this.id,
    required this.name,
    this.locationName,
    required this.active,
    required this.online,
    this.firmwareVersion,
    this.lastSeenAt,
    this.location,
  });

  final int id;
  final String name;
  final String? locationName;
  final bool active;
  final bool online;
  final String? firmwareVersion;
  final DateTime? lastSeenAt;
  final GeoPoint? location;
}
