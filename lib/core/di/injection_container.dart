import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../config/app_config.dart';
import '../fake/fake_api_adapter.dart';
import '../network/auth_refresh_interceptor.dart';
import '../network/dio_client.dart';
import '../network/session_cookies.dart';
import '../router/navigation_service.dart';
import '../../features/auth/di/auth_injection.dart';
import '../../features/dashboard/di/dashboard_injection.dart';
import '../../features/machines/di/machines_injection.dart';
import '../../features/profile/di/profile_injection.dart';
import '../../features/products/di/products_injection.dart';
import '../../features/refunds/di/refunds_injection.dart';
import '../../features/notifications/di/notifications_injection.dart';
import '../../features/inventory/di/inventory_injection.dart';
import '../../features/sales/di/sales_injection.dart';
import '../../features/recommendations/di/recommendations_injection.dart';

final sl = GetIt.instance;

Future<void> setupDependencies() async {
  // Core
  final dio = DioClient.instance;
  await configureSessionCookies(dio);
  if (AppConfig.useFakeData) dio.httpClientAdapter = FakeApiAdapter();
  dio.interceptors.add(AuthRefreshInterceptor(dio, onSessionExpired: NavigationService.goToLogin));
  sl.registerLazySingleton<Dio>(() => dio);

  // Features
  setupAuthDependencies(sl);
  setupNotificationsDependencies(sl);
  setupRefundsDependencies(sl);
  setupProductsDependencies(sl);
  setupProfileDependencies(sl);
  setupMachinesDependencies(sl);
  setupSalesDependencies(sl);
  setupRecommendationsDependencies(sl);
  setupInventoryDependencies(sl);
  setupDashboardDependencies(sl);
}
