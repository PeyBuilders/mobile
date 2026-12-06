import 'package:intl/intl.dart';

/// Formato de México. Requiere `initializeDateFormatting('es_MX')` en `main`.
class Formatters {
  Formatters._();

  static const String _locale = 'es_MX';

  static String money(double amount) =>
      NumberFormat.currency(locale: _locale, symbol: r'$', decimalDigits: 2).format(amount);

  /// 24 h, igual en cualquier idioma; no depende de cargar datos de locale.
  static String time(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  static String dayMonth(DateTime date) =>
      DateFormat('d MMM', _locale).format(date).replaceAll('.', '');
}
