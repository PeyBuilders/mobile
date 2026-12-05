class AppConfig {
  AppConfig._();

  /// Base del API, incluye el prefijo `/api`.
  /// `--dart-define=API_URL=https://<host>/api`
  static const String apiUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://localhost:8080/api',
  );

  /// `--dart-define=USE_FAKE_DATA=false` para usar el API real.
  static const bool useFakeData = bool.fromEnvironment(
    'USE_FAKE_DATA',
    defaultValue: true,
  );

  static const Duration pollInterval = Duration(seconds: 5);
}
