import 'package:get_it/get_it.dart';

import '../data/datasources/notification_remote_datasource.dart';
import '../data/datasources/notification_remote_datasource_impl.dart';
import '../data/repositories/notification_repository_impl.dart';
import '../domain/repositories/notification_repository.dart';
import '../domain/usecases/get_notification_settings_usecase.dart';
import '../domain/usecases/save_notification_settings_usecase.dart';
import '../domain/usecases/send_test_notification_usecase.dart';
import '../presentation/viewmodels/notifications_view_model.dart';

void setupNotificationsDependencies(GetIt sl) {
  sl.registerLazySingleton<NotificationRemoteDatasource>(
    () => NotificationRemoteDatasourceImpl(sl()),
  );
  sl.registerLazySingleton<NotificationRepository>(() => NotificationRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetNotificationSettingsUseCase(sl()));
  sl.registerLazySingleton(() => SaveNotificationSettingsUseCase(sl()));
  sl.registerLazySingleton(() => SendTestNotificationUseCase(sl()));
  sl.registerFactory(
    () => NotificationsViewModel(getSettings: sl(), saveSettings: sl(), sendTest: sl()),
  );
}
