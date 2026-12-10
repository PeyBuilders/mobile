import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pey_app/features/auth/presentation/components/payment_animation.dart';

Widget _app({required bool reduceMotion}) => MaterialApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
      child: const Scaffold(body: Center(child: PaymentAnimation())),
    ),
  ),
);

void main() {
  testWidgets('se repite sin parar', (tester) async {
    await tester.pumpWidget(_app(reduceMotion: false));
    await tester.pump();
    await tester.pump(const Duration(seconds: 30));

    expect(tester.binding.hasScheduledFrame, isTrue);
  });

  testWidgets('con reducir movimiento no se anima', (tester) async {
    await tester.pumpWidget(_app(reduceMotion: true));
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.binding.hasScheduledFrame, isFalse);
  });
}
