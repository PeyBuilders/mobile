import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

import '../network/dio_client.dart';
import '../../features/auth/di/auth_injection.dart';

final sl = GetIt.instance;

void setupDependencies() {
  // Core
  sl.registerLazySingleton<Dio>(() => DioClient.instance);

  // Features
  setupAuthDependencies(sl);
}
