import 'package:get_it/get_it.dart';

import '../data/datasources/machine_remote_datasource.dart';
import '../data/datasources/machine_remote_datasource_impl.dart';
import '../data/datasources/machine_viewer_remote_datasource.dart';
import '../data/datasources/machine_viewer_remote_datasource_impl.dart';
import '../data/repositories/machine_repository_impl.dart';
import '../data/repositories/machine_viewer_repository_impl.dart';
import '../domain/repositories/machine_viewer_repository.dart';
import '../domain/usecases/add_machine_viewer_usecase.dart';
import '../domain/usecases/get_machine_viewers_usecase.dart';
import '../domain/usecases/remove_machine_viewer_usecase.dart';
import '../presentation/viewmodels/machine_viewers_view_model.dart';
import '../domain/repositories/machine_repository.dart';
import '../domain/usecases/create_machine_usecase.dart';
import '../domain/usecases/get_dashboard_machines_usecase.dart';
import '../domain/usecases/get_machine_events_usecase.dart';
import '../domain/usecases/get_machine_usecase.dart';
import '../domain/usecases/get_machines_usecase.dart';
import '../domain/usecases/rotate_machine_key_usecase.dart';
import '../domain/usecases/set_machine_active_usecase.dart';
import '../domain/usecases/update_machine_usecase.dart';
import '../presentation/viewmodels/machine_events_view_model.dart';
import '../presentation/viewmodels/machine_selection_view_model.dart';
import '../presentation/viewmodels/machines_view_model.dart';

void setupMachinesDependencies(GetIt sl) {
  sl.registerLazySingleton<MachineRemoteDatasource>(() => MachineRemoteDatasourceImpl(sl()));
  sl.registerLazySingleton<MachineRepository>(() => MachineRepositoryImpl(sl()));
  sl.registerLazySingleton<MachineViewerRemoteDatasource>(
    () => MachineViewerRemoteDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<MachineViewerRepository>(() => MachineViewerRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetMachineViewersUseCase(sl()));
  sl.registerLazySingleton(() => AddMachineViewerUseCase(sl()));
  sl.registerLazySingleton(() => RemoveMachineViewerUseCase(sl()));
  sl.registerFactoryParam<MachineViewersViewModel, int, void>(
    (machineId, _) => MachineViewersViewModel(
      getViewers: sl(),
      addViewer: sl(),
      removeViewer: sl(),
      machineId: machineId,
    ),
  );
  sl.registerLazySingleton(() => GetDashboardMachinesUseCase(sl()));
  sl.registerLazySingleton(() => GetMachinesUseCase(sl()));
  sl.registerLazySingleton(() => GetMachineUseCase(sl()));
  sl.registerLazySingleton(() => CreateMachineUseCase(sl()));
  sl.registerLazySingleton(() => UpdateMachineUseCase(sl()));
  sl.registerLazySingleton(() => SetMachineActiveUseCase(sl()));
  sl.registerLazySingleton(() => RotateMachineKeyUseCase(sl()));
  sl.registerLazySingleton(() => GetMachineEventsUseCase(sl()));
  sl.registerFactory(() => MachineSelectionViewModel(getDashboardMachines: sl()));
  sl.registerFactory(
    () => MachinesViewModel(
      getMachines: sl(),
      createMachine: sl(),
      updateMachine: sl(),
      setMachineActive: sl(),
      rotateKey: sl(),
    ),
  );
  sl.registerFactoryParam<MachineEventsViewModel, int, void>(
    (machineId, _) => MachineEventsViewModel(getEvents: sl(), machineId: machineId),
  );
}
