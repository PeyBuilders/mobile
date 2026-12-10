import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Máquina y teléfono en un lienzo de [canvasSize]. El teléfono escanea el QR
/// (0 a 0.35), confirma el pago (0.35 a 0.55) y el producto cae (0.55 a 0.85).
class PaymentAnimationPainter extends CustomPainter {
  PaymentAnimationPainter(this.progress) : super(repaint: progress);

  static const Size canvasSize = Size(320, 270);

  /// Producto que se compra: renglón y columna.
  static const (int, int) _chosen = (1, 1);

  static const List<Color> _products = [
    AppColors.warning,
    AppColors.info,
    AppColors.danger,
    AppColors.success,
  ];

  static const List<String> _qr = ['11011', '11010', '00100', '01011', '11001'];

  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / canvasSize.width);
    final t = progress.value;
    _shadow(canvas);
    _machine(canvas, t);
    _signal(canvas, t);
    _phone(canvas, t);
  }

  double _phase(double t, double from, double to) => ((t - from) / (to - from)).clamp(0.0, 1.0);

  RRect _box(double left, double top, double width, double height, double radius) =>
      RRect.fromLTRBR(left, top, left + width, top + height, Radius.circular(radius));

  void _panel(Canvas canvas, RRect box, Color color) {
    canvas.drawRRect(box, Paint()..color = color);
    canvas.drawRRect(
      box,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = AppColors.authEdge,
    );
  }

  void _shadow(Canvas canvas) {
    canvas.drawOval(
      const Rect.fromLTWH(20, 252, 280, 16),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
  }

  void _machine(Canvas canvas, double t) {
    _panel(canvas, _box(30, 6, 170, 252, 20), const Color(0xFF1B1E27));
    _panel(canvas, _box(42, 20, 112, 172, 12), const Color(0xFF0B0D12));

    final fall = Curves.bounceOut.transform(_phase(t, 0.55, 0.85));
    for (var row = 0; row < 3; row++) {
      final shelf = 70.0 + row * 54;
      canvas.drawLine(
        Offset(48, shelf),
        Offset(148, shelf),
        Paint()
          ..strokeWidth = 2
          ..color = AppColors.authEdge,
      );
      for (var column = 0; column < 3; column++) {
        final color = _products[(row + column) % _products.length];
        var position = Offset(52.0 + column * 33, shelf - 36);
        if ((row, column) == _chosen) {
          position = Offset.lerp(position, const Offset(86, 207), fall)!;
          // El que cae se dibuja al final, por delante de la bandeja.
          if (t > 0.55) continue;
        }
        _product(canvas, position, color);
      }
    }

    // Bandeja, con brillo cuando llega el producto.
    final arrived = _phase(t, 0.8, 1);
    _panel(canvas, _box(42, 204, 112, 40, 10), const Color(0xFF0B0D12));
    if (arrived > 0) {
      canvas.drawRRect(
        _box(42, 204, 112, 40, 10),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = AppColors.success.withValues(alpha: arrived),
      );
    }
    if (t > 0.55) {
      _product(
        canvas,
        Offset.lerp(const Offset(85, 88), const Offset(86, 207), fall)!,
        _products[2],
      );
    }

    // Panel lateral: pantalla, botones y ranura.
    _panel(canvas, _box(163, 20, 28, 40, 6), const Color(0xFF0B0D12));
    canvas.drawCircle(
      const Offset(177, 40),
      5,
      Paint()..color = t < 0.45 ? AppColors.warning : AppColors.success,
    );
    for (var i = 0; i < 6; i++) {
      canvas.drawCircle(
        Offset(170 + (i % 2) * 14, 78 + (i ~/ 2) * 14),
        4,
        Paint()..color = AppColors.authEdge,
      );
    }
    canvas.drawRRect(_box(172, 130, 10, 32, 4), Paint()..color = Colors.black);
  }

  void _product(Canvas canvas, Offset at, Color color) {
    canvas.drawRRect(_box(at.dx, at.dy, 24, 34, 7), Paint()..color = color);
    canvas.drawRRect(
      _box(at.dx + 4, at.dy + 11, 16, 9, 3),
      Paint()..color = Colors.white.withValues(alpha: 0.75),
    );
  }

  /// Ondas que viajan del teléfono a la máquina al pagar.
  void _signal(Canvas canvas, double t) {
    final travel = _phase(t, 0.38, 0.62);
    if (travel <= 0 || travel >= 1) return;
    for (var i = 0; i < 3; i++) {
      final step = (travel * 1.5 - i * 0.18).clamp(0.0, 1.0);
      if (step <= 0 || step >= 1) continue;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(236 - step * 46, 120), radius: 16),
        pi * 0.7,
        pi * 0.6,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 3
          ..color = AppColors.success.withValues(alpha: 1 - step),
      );
    }
  }

  void _phone(Canvas canvas, double t) {
    // Se acerca a la máquina al empezar.
    final enter = Curves.easeOutCubic.transform(_phase(t, 0, 0.15));
    canvas.save();
    canvas.translate((1 - enter) * 24, 0);
    _panel(canvas, _box(216, 76, 86, 160, 18), const Color(0xFF262B38));
    canvas.drawRRect(_box(222, 84, 74, 144, 12), Paint()..color = const Color(0xFF07080B));
    canvas.drawRRect(_box(247, 88, 24, 6, 3), Paint()..color = AppColors.authEdge);

    final paid = Curves.easeOutBack.transform(_phase(t, 0.35, 0.52));
    if (t < 0.35) {
      for (var row = 0; row < _qr.length; row++) {
        for (var column = 0; column < _qr.length; column++) {
          if (_qr[row][column] != '1') continue;
          canvas.drawRRect(
            _box(234.0 + column * 10, 130.0 + row * 10, 8.5, 8.5, 2),
            Paint()..color = Colors.white,
          );
        }
      }
      final y = 128 + sin(_phase(t, 0.05, 0.35) * pi) * 52;
      canvas.drawLine(
        Offset(228, y),
        Offset(290, y),
        Paint()
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = AppColors.success,
      );
    } else {
      const center = Offset(259, 154);
      canvas.drawCircle(center, 26 * paid, Paint()..color = AppColors.success);
      final check = Path()
        ..moveTo(247, 155)
        ..lineTo(255, 163)
        ..lineTo(271, 145);
      for (final metric in check.computeMetrics()) {
        canvas.drawPath(
          metric.extractPath(0, metric.length * _phase(t, 0.45, 0.58)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 5
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..color = AppColors.authBackground,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(PaymentAnimationPainter oldDelegate) => oldDelegate.progress != progress;
}
