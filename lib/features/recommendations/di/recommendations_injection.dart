import 'package:get_it/get_it.dart';

import '../data/datasources/recommendation_remote_datasource.dart';
import '../data/datasources/recommendation_remote_datasource_impl.dart';
import '../data/repositories/recommendation_repository_impl.dart';
import '../domain/repositories/recommendation_repository.dart';
import '../domain/usecases/get_recommendation_usecase.dart';
import '../presentation/viewmodels/recommendation_view_model.dart';

void setupRecommendationsDependencies(GetIt sl) {
  sl.registerLazySingleton<RecommendationRemoteDatasource>(
    () => RecommendationRemoteDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<RecommendationRepository>(() => RecommendationRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetRecommendationUseCase(sl()));
  sl.registerFactoryParam<RecommendationViewModel, int, void>(
    (machineId, _) => RecommendationViewModel(getRecommendation: sl(), machineId: machineId),
  );
}
