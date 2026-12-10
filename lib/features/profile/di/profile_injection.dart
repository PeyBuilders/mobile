import 'package:get_it/get_it.dart';

import '../../../core/network/session_cookies.dart';
import '../data/datasources/profile_remote_datasource.dart';
import '../data/datasources/profile_remote_datasource_impl.dart';
import '../data/repositories/profile_repository_impl.dart';
import '../domain/repositories/profile_repository.dart';
import '../domain/usecases/delete_account_usecase.dart';
import '../domain/usecases/get_profile_usecase.dart';
import '../domain/usecases/update_email_usecase.dart';
import '../domain/usecases/update_name_usecase.dart';
import '../presentation/viewmodels/profile_view_model.dart';

void setupProfileDependencies(GetIt sl) {
  sl.registerLazySingleton<ProfileRemoteDatasource>(
    () => ProfileRemoteDatasourceImpl(sl(), clearSession: clearSessionCookies),
  );
  sl.registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetProfileUseCase(sl()));
  sl.registerLazySingleton(() => UpdateNameUseCase(sl()));
  sl.registerLazySingleton(() => UpdateEmailUseCase(sl()));
  sl.registerLazySingleton(() => DeleteAccountUseCase(sl()));
  sl.registerFactory(
    () => ProfileViewModel(
      getProfile: sl(),
      updateName: sl(),
      updateEmail: sl(),
      deleteAccount: sl(),
    ),
  );
}
