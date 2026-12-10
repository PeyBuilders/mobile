import 'package:get_it/get_it.dart';

import '../data/datasources/inventory_remote_datasource.dart';
import '../data/datasources/inventory_remote_datasource_impl.dart';
import '../data/datasources/lane_remote_datasource.dart';
import '../data/datasources/lane_remote_datasource_impl.dart';
import '../data/repositories/inventory_repository_impl.dart';
import '../data/repositories/lane_repository_impl.dart';
import '../domain/repositories/inventory_repository.dart';
import '../domain/repositories/lane_repository.dart';
import '../domain/usecases/assign_lane_product_usecase.dart';
import '../domain/usecases/clear_lane_product_usecase.dart';
import '../domain/usecases/create_lane_usecase.dart';
import '../domain/usecases/delete_lane_usecase.dart';
import '../domain/usecases/get_movements_usecase.dart';
import '../domain/usecases/get_stock_usecase.dart';
import '../domain/usecases/record_movement_usecase.dart';
import '../domain/usecases/set_lane_enabled_usecase.dart';
import '../domain/usecases/update_lane_usecase.dart';
import '../presentation/viewmodels/inventory_view_model.dart';
import '../presentation/viewmodels/movements_view_model.dart';

void setupInventoryDependencies(GetIt sl) {
  sl.registerLazySingleton<InventoryRemoteDatasource>(() => InventoryRemoteDatasourceImpl(sl()));
  sl.registerLazySingleton<InventoryRepository>(() => InventoryRepositoryImpl(sl()));
  sl.registerLazySingleton<LaneRemoteDatasource>(() => LaneRemoteDatasourceImpl(sl()));
  sl.registerLazySingleton<LaneRepository>(() => LaneRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetStockUseCase(sl()));
  sl.registerLazySingleton(() => RecordMovementUseCase(sl()));
  sl.registerLazySingleton(() => GetMovementsUseCase(sl()));
  sl.registerLazySingleton(() => CreateLaneUseCase(sl()));
  sl.registerLazySingleton(() => UpdateLaneUseCase(sl()));
  sl.registerLazySingleton(() => AssignLaneProductUseCase(sl()));
  sl.registerLazySingleton(() => ClearLaneProductUseCase(sl()));
  sl.registerLazySingleton(() => SetLaneEnabledUseCase(sl()));
  sl.registerLazySingleton(() => DeleteLaneUseCase(sl()));
  sl.registerFactoryParam<InventoryViewModel, int, void>(
    (machineId, _) => InventoryViewModel(
      machineId: machineId,
      getStock: sl(),
      recordMovement: sl(),
      createLane: sl(),
      updateLane: sl(),
      assignProduct: sl(),
      clearProduct: sl(),
      setLaneEnabled: sl(),
      deleteLane: sl(),
      getProducts: sl(),
    ),
  );
  sl.registerFactoryParam<MovementsViewModel, int, int>(
    (machineId, laneId) =>
        MovementsViewModel(getMovements: sl(), machineId: machineId, laneId: laneId),
  );
}
