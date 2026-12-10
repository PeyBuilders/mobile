import '../../domain/entities/notification_settings_entity.dart';
import '../../domain/entities/test_notification_entity.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_datasource.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  NotificationRepositoryImpl(this._datasource);

  final NotificationRemoteDatasource _datasource;

  @override
  Future<NotificationSettingsEntity> getSettings() async =>
      (await _datasource.getSettings()).toEntity();

  @override
  Future<void> saveSettings(bool notifyEmail, String telegramChatId) =>
      _datasource.saveSettings(notifyEmail, telegramChatId);

  @override
  Future<TestNotificationEntity> sendTest() async => (await _datasource.sendTest()).toEntity();
}
