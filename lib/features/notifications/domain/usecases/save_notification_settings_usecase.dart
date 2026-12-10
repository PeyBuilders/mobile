import '../repositories/notification_repository.dart';

class SaveNotificationSettingsUseCase {
  SaveNotificationSettingsUseCase(this._repository);

  final NotificationRepository _repository;

  Future<void> call(bool notifyEmail, String telegramChatId) =>
      _repository.saveSettings(notifyEmail, telegramChatId);
}
