import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../utils/geo_point.dart';

/// Mapa de OpenStreetMap teñido de azul noche. No necesita claves.
class AppMap extends StatelessWidget {
  const AppMap({
    super.key,
    this.points = const [],
    this.markers = const [],
    this.onTap,
    this.draggable = true,
    this.tileProvider,
    this.fitPadding = const EdgeInsets.all(48),
    this.attributionAlignment = Alignment.bottomRight,
  });

  /// Centro del país, cuando todavía no hay nada que mostrar.
  static const LatLng _fallback = LatLng(23.6, -102.5);

  /// Puntos que deben quedar a la vista al abrir.
  final List<GeoPoint> points;
  final List<Marker> markers;
  final void Function(GeoPoint point)? onTap;

  /// `false` dentro de una lista, para no competir con su desplazamiento.
  final bool draggable;

  /// Margen que no debe usarse al encuadrar (p. ej. lo que tapa un panel).
  final EdgeInsets fitPadding;
  final Alignment attributionAlignment;

  /// Solo para pruebas: evita pedir mosaicos a la red.
  final TileProvider? tileProvider;

  /// Invierte la claridad del mosaico: el terreno claro queda azul muy oscuro
  /// y los textos, claros. Cada renglón es un canal: pesos de R, G y B, alfa y
  /// desplazamiento.
  static const ColorFilter _nightFilter = ColorFilter.matrix([
    -0.174, -0.587, -0.059, 0, 219, //
    -0.186, -0.627, -0.063, 0, 238, //
    -0.208, -0.701, -0.071, 0, 274, //
    0, 0, 0, 1, 0, //
  ]);

  static Widget _night(BuildContext context, Widget tile, TileImage image) =>
      ColorFiltered(colorFilter: _nightFilter, child: tile);

  static LatLng latLng(GeoPoint point) => LatLng(point.latitude, point.longitude);

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        // Se ve mientras cargan los mosaicos o sin conexión.
        backgroundColor: AppColors.background,
        initialCenter: points.isEmpty ? _fallback : latLng(points.first),
        initialZoom: points.isEmpty ? 4.5 : 16,
        initialCameraFit: points.isEmpty
            ? null
            : CameraFit.coordinates(
                coordinates: points.map(latLng).toList(),
                padding: fitPadding,
                maxZoom: 16,
              ),
        interactionOptions: InteractionOptions(
          flags: draggable
              ? InteractiveFlag.all & ~InteractiveFlag.rotate
              : InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom,
        ),
        onTap: onTap == null
            ? null
            : (_, point) => onTap!(GeoPoint(point.latitude, point.longitude)),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          tileBuilder: _night,
          userAgentPackageName: 'com.pey.pey_app',
          tileProvider: tileProvider,
        ),
        MarkerLayer(markers: markers),
        // Fuera de la barra de estado cuando el mapa llega hasta arriba.
        SafeArea(
          child: SimpleAttributionLayer.singleLink(
            text: '© OpenStreetMap contributors',
            alignment: attributionAlignment,
          ),
        ),
      ],
    );
  }
}
