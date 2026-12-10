import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Las medidas son proporciones del ancho y alto de la pantalla.
class AuthBackgroundPainter extends CustomPainter {
  const AuthBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final topEdge = Path()
      ..moveTo(w * 0.41, 0)
      ..cubicTo(w * 0.35, h * 0.06, w * 0.24, h * 0.10, w * 0.13, h * 0.12)
      ..cubicTo(w * 0.07, h * 0.132, w * 0.03, h * 0.142, 0, h * 0.154);
    _wave(
      canvas,
      Path.from(topEdge)
        ..lineTo(0, 0)
        ..close(),
      topEdge,
      Rect.fromLTWH(0, 0, w * 0.41, h * 0.154),
      begin: Alignment.bottomRight,
      end: Alignment.topLeft,
    );

    final bottomEdge = Path()
      ..moveTo(w, h * 0.775)
      ..cubicTo(w * 0.91, h * 0.82, w * 0.83, h * 0.83, w * 0.71, h * 0.85)
      ..cubicTo(w * 0.53, h * 0.885, w * 0.38, h * 0.93, w * 0.28, h);
    _wave(
      canvas,
      Path.from(bottomEdge)
        ..lineTo(w, h)
        ..close(),
      bottomEdge,
      Rect.fromLTWH(w * 0.28, h * 0.775, w * 0.72, h * 0.225),
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    // Reflejo de la esquina inferior izquierda.
    final corner = Rect.fromCircle(center: Offset(0, h), radius: w * 0.5);
    canvas.drawRect(
      corner,
      Paint()
        ..shader = RadialGradient(
          colors: [AppColors.authWave, AppColors.authWave.withValues(alpha: 0)],
        ).createShader(corner),
    );
  }

  void _wave(
    Canvas canvas,
    Path shape,
    Path edge,
    Rect bounds, {
    required Alignment begin,
    required Alignment end,
  }) {
    canvas.drawPath(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: begin,
          end: end,
          colors: const [AppColors.authWave, AppColors.authBackground],
        ).createShader(bounds),
    );
    canvas.drawPath(
      edge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.authEdge,
    );
  }

  @override
  bool shouldRepaint(AuthBackgroundPainter oldDelegate) => false;
}
