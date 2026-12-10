import 'package:dio/dio.dart';

import '../config/app_config.dart';

class DioClient {
  DioClient._();

  /// Sin registro de peticiones: los cuerpos llevan contraseñas y la clave
  /// de la máquina.
  static Dio get instance => Dio(
    BaseOptions(
      baseUrl: AppConfig.apiUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      contentType: Headers.jsonContentType,
    ),
  );
}
