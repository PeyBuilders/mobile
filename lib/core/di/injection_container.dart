import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../fake/fake_machine_store.dart';
import '../network/auth_refresh_interceptor.dart';
import '../network/dio_client.dart';
import '../network/session_cookies.dart';
import '../router/navigation_service.dart';
import '../../features/auth/di/auth_injection.dart';
import '../../features/dashboard/di/dashboard_injection.dart';
import '../../features/inventory/di/inventory_injection.dart';
import '../../features/sales/di/sales_injection.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  // Core
  final dio = DioClient.instance;
  await configureSessionCookies(dio);
  dio.interceptors.add(AuthRefreshInterceptor(dio, onSessionExpired: NavigationService.goToLogin));
  sl.registerLazySingleton<Dio>(() => dio);
  sl.registerLazySingleton<FakeMachineStore>(() => FakeMachineStore());

  // Features
  setupAuthDependencies(sl);
  setupSalesDependencies(sl);
  setupInventoryDependencies(sl);
  setupDashboardDependencies(sl);
}
