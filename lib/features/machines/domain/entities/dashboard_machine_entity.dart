import '../../../../core/utils/geo_point.dart';

/// Máquina que el usuario puede ver: propia o compartida solo para lectura.
class DashboardMachineEntity {
  const DashboardMachineEntity({
    required this.id,
    required this.name,
    required this.isOwner,
    this.locationName,
    this.location,
    this.online,
  });

  final int id;
  final String name;
  final bool isOwner;
  final String? locationName;

  /// `null` mientras no se haya marcado en el mapa.
  final GeoPoint? location;

  /// `null` si el API no lo informa.
  final bool? online;
}
