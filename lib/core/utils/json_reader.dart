/// Lectura tolerante de JSON del API: números enteros o decimales y fechas
/// ISO-8601 con zona convertidas a hora local.
class JsonReader {
  JsonReader._();

  static double toDouble(Object? value) => (value as num).toDouble();

  static DateTime toLocalDate(Object? value) => DateTime.parse(value as String).toLocal();

  static DateTime? toLocalDateOrNull(Object? value) =>
      value == null ? null : toLocalDate(value);
}
