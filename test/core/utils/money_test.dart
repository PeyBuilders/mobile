import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pey_app/core/utils/formatters.dart';
import 'package:pey_app/core/utils/money.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es_MX'));

  test('suma exacta, sin errores de double', () {
    final total = Money.fromJson(0.1) + Money.fromJson(0.2);
    expect(total, Money.fromJson(0.3));
    expect(total.toJson(), 0.3);
  });

  test('lee texto con coma o punto', () {
    expect(Money.parse('12,50'), const Money(1250));
    expect(Money.parse(' 15 '), const Money(1500));
  });

  test('formato de pesos con miles y dos decimales', () {
    expect(Formatters.money(const Money(34500)), '\$345.00');
    expect(Formatters.money(const Money(123450)), '\$1,234.50');
    expect(Formatters.money(const Money(100000005)), '\$1,000,000.05');
  });

  test('hora, fecha corta y fecha del servidor (Ciudad de México)', () {
    expect(Formatters.time(DateTime(2026, 12, 8, 13, 1)), '13:01');
    expect(Formatters.dayMonth(DateTime(2026, 12, 8)), '8 dic');
    expect(Formatters.serverDate(DateTime.utc(2026, 12, 9, 3)), '2026-12-08');
    expect(Formatters.serverDate(DateTime.utc(2026, 12, 9, 7)), '2026-12-09');
  });
}
