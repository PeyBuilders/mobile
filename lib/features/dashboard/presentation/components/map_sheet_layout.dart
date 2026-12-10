import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// El mapa ocupa todo y encima va un panel que se desliza (o se toca su
/// agarradera) para ver más.
class MapSheetLayout extends StatefulWidget {
  const MapSheetLayout({super.key, required this.map, required this.panel});

  /// Recibe el margen que el panel y los bordes le tapan al mapa.
  final Widget Function(EdgeInsets covered) map;
  final Widget Function(ScrollController controller, Widget handle) panel;

  static const double initialSize = 0.42;
  static const double minSize = 0.16;
  static const double maxSize = 1;

  @override
  State<MapSheetLayout> createState() => _MapSheetLayoutState();
}

class _MapSheetLayoutState extends State<MapSheetLayout> {
  final _sheet = DraggableScrollableController();

  @override
  void dispose() {
    _sheet.dispose();
    super.dispose();
  }

  void _toggle() {
    if (!_sheet.isAttached) return;
    _sheet.animateTo(
      _sheet.size > 0.8 ? MapSheetLayout.initialSize : MapSheetLayout.maxSize,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  Widget get _handle => Semantics(
    button: true,
    label: 'Ampliar o reducir el resumen',
    child: InkWell(
      onTap: _toggle,
      child: SizedBox(
        height: 28,
        child: Center(
          child: Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: AppColors.authEdge,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        // En pantallas muy bajas se deja un hueco mínimo para encuadrar.
        final bottom = max(0.0, min(height * MapSheetLayout.initialSize + 16, height - 120));
        return Stack(
          children: [
            Positioned.fill(child: widget.map(EdgeInsets.fromLTRB(72, 112, 72, bottom))),
            // El panel no se mete bajo la barra de estado.
            SafeArea(
              bottom: false,
              child: DraggableScrollableSheet(
                controller: _sheet,
                initialChildSize: MapSheetLayout.initialSize,
                minChildSize: MapSheetLayout.minSize,
                maxChildSize: MapSheetLayout.maxSize,
                snap: true,
                snapSizes: const [MapSheetLayout.initialSize],
                builder: (context, controller) => DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    border: Border(top: BorderSide(color: AppColors.authEdge)),
                    boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 18)],
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    // Permite arrastrar también con el ratón (web).
                    child: ScrollConfiguration(
                      behavior: ScrollConfiguration.of(context)
                          .copyWith(dragDevices: PointerDeviceKind.values.toSet()),
                      child: widget.panel(controller, _handle),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
