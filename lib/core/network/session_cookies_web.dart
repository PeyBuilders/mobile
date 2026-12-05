import 'package:dio/browser.dart';
import 'package:dio/dio.dart';

/// Web: el navegador maneja las cookies; solo hay que enviarlas en
/// peticiones a otro dominio.
Future<void> configureSessionCookies(Dio dio) async {
  dio.httpClientAdapter = BrowserHttpClientAdapter(withCredentials: true);
}
