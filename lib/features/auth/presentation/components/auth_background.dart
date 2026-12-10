import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import 'auth_background_painter.dart';

/// Fondo del inicio de sesión: dos ondas suaves sobre casi negro.
class AuthBackground extends StatelessWidget {
  const AuthBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.authBackground,
      child: CustomPaint(painter: const AuthBackgroundPainter(), child: child),
    );
  }
}
