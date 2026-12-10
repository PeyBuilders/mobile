import 'package:get_it/get_it.dart';

import '../data/datasources/dashboard_remote_datasource.dart';
import '../data/datasources/dashboard_remote_datasource_impl.dart';
import '../data/repositories/dashboard_repository_impl.dart';
import '../domain/repositories/dashboard_repository.dart';
import '../domain/usecases/get_daily_sales_usecase.dart';
import '../presentation/viewmodels/dashboard_view_model.dart';

void setupDashboardDependencies(GetIt sl) {
  sl.registerLazySingleton<DashboardRemoteDatasource>(() => DashboardRemoteDatasourceImpl(sl()));
  sl.registerLazySingleton<DashboardRepository>(() => DashboardRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetDailySalesUseCase(sl()));
  sl.registerFactoryParam<DashboardViewModel, int, bool>(
    (machineId, isOwner) => DashboardViewModel(
      machineId: machineId,
      isOwner: isOwner,
      getDailySales: sl(),
      getSales: sl(),
      getMachine: sl(),
    ),
  );
}
