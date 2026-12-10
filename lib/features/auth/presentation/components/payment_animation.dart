import 'package:material_ui/material_ui.dart';

import 'payment_animation_painter.dart';

/// Compra con CoDi en bucle: el teléfono paga y la máquina entrega.
class PaymentAnimation extends StatefulWidget {
  const PaymentAnimation({super.key});

  @override
  State<PaymentAnimation> createState() => _PaymentAnimationState();
}

class _PaymentAnimationState extends State<PaymentAnimation> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    // Pasado 1 la escena queda quieta: una pausa antes de repetir.
    upperBound: 1.3,
    duration: const Duration(milliseconds: 4600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Con "reducir movimiento" se muestra solo el final.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Animación: pago con código QR en la máquina expendedora',
      child: RepaintBoundary(
        child: CustomPaint(
          size: PaymentAnimationPainter.canvasSize,
          painter: PaymentAnimationPainter(_controller),
        ),
      ),
    );
  }
}
