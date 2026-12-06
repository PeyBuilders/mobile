import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pey_app/core/utils/formatters.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es_MX'));

  test('money(345) == "\$345.00", money(1234.5) == "\$1,234.50"', () {
    expect(Formatters.money(345), '\$345.00');
    expect(Formatters.money(1234.5), '\$1,234.50');
  });

  test('time da hora en 24 h', () {
    expect(Formatters.time(DateTime(2026, 12, 8, 13, 1)), '13:01');
  });

  test('dayMonth da "8 dic"', () {
    expect(Formatters.dayMonth(DateTime(2026, 12, 8)), '8 dic');
  });
}
