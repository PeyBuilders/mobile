/// Coordenadas en grados decimales (WGS 84).
class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);

  final double latitude;
  final double longitude;

  /// `null` si el API no manda las dos coordenadas.
  static GeoPoint? fromJson(Object? latitude, Object? longitude) =>
      latitude is num && longitude is num
      ? GeoPoint(latitude.toDouble(), longitude.toDouble())
      : null;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint && other.latitude == latitude && other.longitude == longitude;

  @override
  int get hashCode => Object.hash(latitude, longitude);
}
