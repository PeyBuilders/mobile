import '../entities/notification_settings_entity.dart';
import '../entities/test_notification_entity.dart';

abstract class NotificationRepository {
  Future<NotificationSettingsEntity> getSettings();
  Future<void> saveSettings(bool notifyEmail, String telegramChatId);
  Future<TestNotificationEntity> sendTest();
}
