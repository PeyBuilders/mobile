import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:path_provider/path_provider.dart';

/// Android/iOS: guarda las cookies de sesión en disco para que sobrevivan
/// al cierre de la app.
Future<void> configureSessionCookies(Dio dio) async {
  final dir = await getApplicationSupportDirectory();
  final jar = PersistCookieJar(storage: FileStorage('${dir.path}/cookies/'));
  dio.interceptors.add(CookieManager(jar));
}
