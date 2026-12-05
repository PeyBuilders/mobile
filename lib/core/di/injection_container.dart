import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../network/auth_refresh_interceptor.dart';
import '../network/dio_client.dart';
import '../network/session_cookies.dart';
import '../router/navigation_service.dart';
import '../../features/auth/di/auth_injection.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  // Core
  final dio = DioClient.instance;
  await configureSessionCookies(dio);
  dio.interceptors.add(
    AuthRefreshInterceptor(dio, onSessionExpired: NavigationService.goToLogin),
  );
  sl.registerLazySingleton<Dio>(() => dio);

  // Features
  setupAuthDependencies(sl);
}
