import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../domain/entities/notification_settings_entity.dart';
import '../../domain/entities/test_notification_entity.dart';
import '../../domain/usecases/get_notification_settings_usecase.dart';
import '../../domain/usecases/save_notification_settings_usecase.dart';
import '../../domain/usecases/send_test_notification_usecase.dart';

class NotificationsViewModel extends PollingViewModel<NotificationSettingsEntity> {
  NotificationsViewModel({
    required GetNotificationSettingsUseCase getSettings,
    required SaveNotificationSettingsUseCase saveSettings,
    required SendTestNotificationUseCase sendTest,
  }) : _getSettings = getSettings,
       _saveSettings = saveSettings,
       _sendTest = sendTest;

  final GetNotificationSettingsUseCase _getSettings;
  final SaveNotificationSettingsUseCase _saveSettings;
  final SendTestNotificationUseCase _sendTest;
  TestNotificationEntity? _testResult;

  TestNotificationEntity? get testResult => _testResult;

  @override
  Future<NotificationSettingsEntity> fetch() => _getSettings();

  Future<bool> save(bool notifyEmail, String telegramChatId) =>
      submit(() => _saveSettings(notifyEmail, telegramChatId));

  Future<bool> sendTest() => submit(() async => _testResult = await _sendTest());
}
