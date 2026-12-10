/// Lectura de fechas del API. Llegan sin zona, en hora de Ciudad de México,
/// y se muestran tal cual.
class JsonReader {
  JsonReader._();

  static DateTime toDate(Object? value) => DateTime.parse(value as String);

  static DateTime? toDateOrNull(Object? value) => value == null ? null : toDate(value);
}
