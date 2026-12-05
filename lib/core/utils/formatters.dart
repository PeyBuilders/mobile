import 'package:intl/intl.dart';

/// Formato de México. Requiere `initializeDateFormatting('es_MX')` en `main`.
class Formatters {
  Formatters._();

  static const String _locale = 'es_MX';

  static String money(double amount) =>
      NumberFormat.currency(locale: _locale, symbol: r'$', decimalDigits: 2).format(amount);

  static String time(DateTime date) => DateFormat('HH:mm', _locale).format(date);

  static String dayMonth(DateTime date) =>
      DateFormat('d MMM', _locale).format(date).replaceAll('.', '');
}
