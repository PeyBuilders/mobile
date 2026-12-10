import 'package:get_it/get_it.dart';

import '../data/datasources/sales_remote_datasource.dart';
import '../data/datasources/sales_remote_datasource_impl.dart';
import '../data/repositories/sales_repository_impl.dart';
import '../domain/repositories/sales_repository.dart';
import '../domain/usecases/get_sales_usecase.dart';
import '../presentation/viewmodels/sales_view_model.dart';

void setupSalesDependencies(GetIt sl) {
  sl.registerLazySingleton<SalesRemoteDatasource>(() => SalesRemoteDatasourceImpl(sl()));
  sl.registerLazySingleton<SalesRepository>(() => SalesRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetSalesUseCase(sl()));
  sl.registerFactoryParam<SalesViewModel, int, void>(
    (machineId, _) => SalesViewModel(getSales: sl(), machineId: machineId),
  );
}
