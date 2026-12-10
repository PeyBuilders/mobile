import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

/// Mosaicos en blanco: las pruebas no piden nada a la red.
class FakeTileProvider extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) =>
      MemoryImage(TileProvider.transparentImage);
}
