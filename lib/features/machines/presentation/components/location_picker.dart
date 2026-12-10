import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/shared/widgets/app_map.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/geo_point.dart';

/// El dueño toca el mapa donde está la máquina. Devuelve el punto o `null`.
class LocationPicker extends StatefulWidget {
  const LocationPicker({super.key, this.initial});

  final GeoPoint? initial;

  @override
  State<LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<LocationPicker> {
  late GeoPoint? _point = widget.initial;

  @override
  Widget build(BuildContext context) {
    final point = _point;
    return Scaffold(
      appBar: AppBar(title: const Text('Ubicar máquina')),
      body: AppMap(
        points: [?widget.initial],
        onTap: (value) => setState(() => _point = value),
        markers: [
          if (point != null)
            Marker(
              point: AppMap.latLng(point),
              width: 48,
              height: 48,
              alignment: Alignment.topCenter,
              child: const Icon(Icons.location_on, size: 48, color: AppColors.info),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: point == null ? null : () => Navigator.of(context).pop(point),
            child: Text(point == null ? 'Toca el mapa donde está' : 'Guardar ubicación'),
          ),
        ),
      ),
    );
  }
}
