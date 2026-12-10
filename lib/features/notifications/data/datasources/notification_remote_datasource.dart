import '../dtos/notification_settings_response_dto.dart';
import '../dtos/test_notification_response_dto.dart';

abstract class NotificationRemoteDatasource {
  Future<NotificationSettingsResponseDto> getSettings();
  Future<void> saveSettings(bool notifyEmail, String telegramChatId);
  Future<TestNotificationResponseDto> sendTest();
}
