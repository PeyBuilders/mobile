import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pey_app/core/shared/widgets/app_spotlight.dart';

void main() {
  testWidgets('la luz no tapa los toques', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        builder: (_, child) => AppSpotlight(child: child!),
        home: Scaffold(
          body: FilledButton(onPressed: () => taps++, child: const Text('Tocar')),
        ),
      ),
    );

    await tester.tap(find.text('Tocar'));

    expect(taps, 1);
  });
}
