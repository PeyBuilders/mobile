import 'package:get_it/get_it.dart';

import '../../../core/config/app_config.dart';
import '../data/datasources/sales_fake_datasource_impl.dart';
import '../data/datasources/sales_remote_datasource.dart';
import '../data/datasources/sales_remote_datasource_impl.dart';
import '../data/repositories/sales_repository_impl.dart';
import '../domain/repositories/sales_repository.dart';
import '../domain/usecases/get_sale_usecase.dart';
import '../domain/usecases/get_sales_usecase.dart';
import '../domain/usecases/resolve_sale_usecase.dart';
import '../presentation/viewmodels/sale_detail_view_model.dart';
import '../presentation/viewmodels/sales_view_model.dart';

void setupSalesDependencies(GetIt sl) {
  sl.registerLazySingleton<SalesRemoteDatasource>(
    () => AppConfig.useFakeData ? SalesFakeDatasourceImpl(sl()) : SalesRemoteDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<SalesRepository>(() => SalesRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetSalesUseCase(sl()));
  sl.registerLazySingleton(() => GetSaleUseCase(sl()));
  sl.registerLazySingleton(() => ResolveSaleUseCase(sl()));
  sl.registerFactory(() => SalesViewModel(getSales: sl()));
  sl.registerFactory(() => SaleDetailViewModel(getSale: sl(), resolveSale: sl()));
}
