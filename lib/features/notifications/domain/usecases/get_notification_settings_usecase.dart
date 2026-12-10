import '../entities/notification_settings_entity.dart';
import '../repositories/notification_repository.dart';

class GetNotificationSettingsUseCase {
  GetNotificationSettingsUseCase(this._repository);

  final NotificationRepository _repository;

  Future<NotificationSettingsEntity> call() => _repository.getSettings();
}
