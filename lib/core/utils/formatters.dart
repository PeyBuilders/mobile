import 'package:intl/intl.dart';

import 'money.dart';

/// Formato de México. Requiere `initializeDateFormatting('es_MX')` en `main`.
class Formatters {
  Formatters._();

  static const String _locale = 'es_MX';

  static String money(Money amount) {
    final parts = amount.plain.replaceFirst('-', '').split('.');
    final whole = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');
    return '${amount.cents < 0 ? '-' : ''}\$$whole.${parts[1]}';
  }

  /// 24 h, igual en cualquier idioma; no depende de cargar datos de locale.
  static String time(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';

  static String dayMonth(DateTime date) =>
      DateFormat('d MMM', _locale).format(date).replaceAll('.', '');

  static String dateTime(DateTime date) => '${dayMonth(date)}, ${time(date)}';

  /// Fecha de hoy en Ciudad de México (UTC-6, sin horario de verano), como la
  /// espera el API: `AAAA-MM-DD`.
  static String serverDate(DateTime now) =>
      now.toUtc().subtract(const Duration(hours: 6)).toIso8601String().substring(0, 10);
}
