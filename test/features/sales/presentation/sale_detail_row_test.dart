import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pey_app/features/sales/presentation/components/sale_detail_row.dart';

void main() {
  testWidgets('el valor queda alineado al borde derecho', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(width: 300, child: SaleDetailRow(label: 'Carril', value: '1')),
        ),
      ),
    );

    final rowRight = tester.getTopRight(find.byType(SaleDetailRow)).dx;
    final valueRight = tester.getTopRight(find.text('1')).dx;
    expect(rowRight - valueRight, lessThan(1));
  });
}
