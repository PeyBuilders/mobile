import 'package:get_it/get_it.dart';

import '../data/datasources/product_remote_datasource.dart';
import '../data/datasources/product_remote_datasource_impl.dart';
import '../data/repositories/product_repository_impl.dart';
import '../domain/repositories/product_repository.dart';
import '../domain/usecases/delete_product_usecase.dart';
import '../domain/usecases/get_products_usecase.dart';
import '../domain/usecases/save_product_usecase.dart';
import '../domain/usecases/set_product_active_usecase.dart';
import '../presentation/viewmodels/products_view_model.dart';

void setupProductsDependencies(GetIt sl) {
  sl.registerLazySingleton<ProductRemoteDatasource>(() => ProductRemoteDatasourceImpl(sl()));
  sl.registerLazySingleton<ProductRepository>(() => ProductRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetProductsUseCase(sl()));
  sl.registerLazySingleton(() => SaveProductUseCase(sl()));
  sl.registerLazySingleton(() => SetProductActiveUseCase(sl()));
  sl.registerLazySingleton(() => DeleteProductUseCase(sl()));
  sl.registerFactory(
    () => ProductsViewModel(
      getProducts: sl(),
      saveProduct: sl(),
      setProductActive: sl(),
      deleteProduct: sl(),
    ),
  );
}
