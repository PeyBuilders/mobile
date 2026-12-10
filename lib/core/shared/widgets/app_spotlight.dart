import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

/// Haz de luz fijo que cae desde arriba al centro en toda la app. No intercepta
/// toques.
class AppSpotlight extends StatelessWidget {
  const AppSpotlight({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        RepaintBoundary(child: child),
        Positioned.fill(
          child: IgnorePointer(
            // Estirado a lo alto: parece un reflector. El radio no pasa de
            // medio ancho para que la luz se apague antes de los bordes.
            child: Transform.scale(
              scaleX: 1,
              scaleY: 2.3,
              alignment: Alignment.topCenter,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  backgroundBlendMode: BlendMode.plus,
                  gradient: RadialGradient(
                    center: Alignment.topCenter,
                    radius: 0.5,
                    colors: [
                      AppColors.spotlight.withValues(alpha: 0.30),
                      AppColors.spotlight.withValues(alpha: 0.09),
                      AppColors.spotlight.withValues(alpha: 0),
                    ],
                    stops: const [0, 0.45, 1],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
