import 'package:get_it/get_it.dart';

import '../data/datasources/refund_remote_datasource.dart';
import '../data/datasources/refund_remote_datasource_impl.dart';
import '../data/repositories/refund_repository_impl.dart';
import '../domain/repositories/refund_repository.dart';
import '../domain/usecases/get_refunds_usecase.dart';
import '../domain/usecases/register_refund_usecase.dart';
import '../presentation/viewmodels/refunds_view_model.dart';

void setupRefundsDependencies(GetIt sl) {
  sl.registerLazySingleton<RefundRemoteDatasource>(() => RefundRemoteDatasourceImpl(sl()));
  sl.registerLazySingleton<RefundRepository>(() => RefundRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetRefundsUseCase(sl()));
  sl.registerLazySingleton(() => RegisterRefundUseCase(sl()));
  sl.registerFactory(() => RefundsViewModel(getRefunds: sl(), registerRefund: sl()));
}
