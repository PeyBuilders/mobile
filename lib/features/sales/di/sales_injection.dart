import 'package:get_it/get_it.dart';

import '../data/datasources/sales_remote_datasource.dart';
import '../data/datasources/sales_remote_datasource_impl.dart';
import '../data/datasources/product_sales_remote_datasource.dart';
import '../data/datasources/product_sales_remote_datasource_impl.dart';
import '../data/repositories/product_sales_repository_impl.dart';
import '../data/repositories/sales_repository_impl.dart';
import '../domain/repositories/product_sales_repository.dart';
import '../domain/usecases/get_product_sales_usecase.dart';
import '../presentation/viewmodels/product_sales_view_model.dart';
import '../domain/repositories/sales_repository.dart';
import '../domain/usecases/get_sales_usecase.dart';
import '../presentation/viewmodels/sales_view_model.dart';

void setupSalesDependencies(GetIt sl) {
  sl.registerLazySingleton<SalesRemoteDatasource>(() => SalesRemoteDatasourceImpl(sl()));
  sl.registerLazySingleton<SalesRepository>(() => SalesRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetSalesUseCase(sl()));
  sl.registerLazySingleton<ProductSalesRemoteDatasource>(
    () => ProductSalesRemoteDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<ProductSalesRepository>(() => ProductSalesRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetProductSalesUseCase(sl()));
  sl.registerFactoryParam<ProductSalesViewModel, int, void>(
    (machineId, _) => ProductSalesViewModel(getProductSales: sl(), machineId: machineId),
  );
  sl.registerFactoryParam<SalesViewModel, int, void>(
    (machineId, _) => SalesViewModel(getSales: sl(), machineId: machineId),
  );
}
