import 'package:get_it/get_it.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/session_cookies.dart';
import '../data/datasources/auth_fake_datasource_impl.dart';
import '../data/datasources/auth_remote_datasource.dart';
import '../data/datasources/auth_remote_datasource_impl.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';
import '../domain/usecases/get_current_user_usecase.dart';
import '../domain/usecases/login_usecase.dart';
import '../domain/usecases/logout_usecase.dart';
import '../domain/usecases/register_usecase.dart';
import '../presentation/viewmodels/auth_view_model.dart';

void setupAuthDependencies(GetIt sl) {
  sl.registerLazySingleton<AuthRemoteDatasource>(
    () => AppConfig.useFakeData
        ? AuthFakeDatasourceImpl()
        : AuthRemoteDatasourceImpl(sl(), clearSession: clearSessionCookies),
  );

  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));

  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => RegisterUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));

  sl.registerFactory(
    () => AuthViewModel(
      loginUseCase: sl(),
      registerUseCase: sl(),
      getCurrentUserUseCase: sl(),
      logoutUseCase: sl(),
    ),
  );
}
