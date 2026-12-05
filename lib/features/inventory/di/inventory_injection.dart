import 'package:get_it/get_it.dart';

import '../../../core/config/app_config.dart';
import '../data/datasources/inventory_fake_datasource_impl.dart';
import '../data/datasources/inventory_remote_datasource.dart';
import '../data/datasources/inventory_remote_datasource_impl.dart';
import '../data/repositories/inventory_repository_impl.dart';
import '../domain/repositories/inventory_repository.dart';
import '../domain/usecases/get_lanes_usecase.dart';
import '../domain/usecases/restock_lane_usecase.dart';
import '../domain/usecases/update_lane_usecase.dart';
import '../presentation/viewmodels/inventory_view_model.dart';

void setupInventoryDependencies(GetIt sl) {
  sl.registerLazySingleton<InventoryRemoteDatasource>(
    () => AppConfig.useFakeData
        ? InventoryFakeDatasourceImpl(sl())
        : InventoryRemoteDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<InventoryRepository>(() => InventoryRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetLanesUseCase(sl()));
  sl.registerLazySingleton(() => RestockLaneUseCase(sl()));
  sl.registerLazySingleton(() => UpdateLaneUseCase(sl()));
  sl.registerFactory(() => InventoryViewModel(getLanes: sl(), restockLane: sl(), updateLane: sl()));
}
