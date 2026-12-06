import 'package:get_it/get_it.dart';

import '../../../core/config/app_config.dart';
import '../data/datasources/dashboard_fake_datasource_impl.dart';
import '../data/datasources/dashboard_remote_datasource.dart';
import '../data/datasources/dashboard_remote_datasource_impl.dart';
import '../data/repositories/dashboard_repository_impl.dart';
import '../domain/repositories/dashboard_repository.dart';
import '../domain/usecases/get_today_summary_usecase.dart';
import '../presentation/viewmodels/dashboard_view_model.dart';

void setupDashboardDependencies(GetIt sl) {
  sl.registerLazySingleton<DashboardRemoteDatasource>(
    () => AppConfig.useFakeData
        ? DashboardFakeDatasourceImpl(sl())
        : DashboardRemoteDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<DashboardRepository>(() => DashboardRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetTodaySummaryUseCase(sl()));
  sl.registerFactory(() => DashboardViewModel(getTodaySummary: sl()));
}
