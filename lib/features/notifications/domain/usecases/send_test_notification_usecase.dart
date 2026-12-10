import '../entities/test_notification_entity.dart';
import '../repositories/notification_repository.dart';

class SendTestNotificationUseCase {
  SendTestNotificationUseCase(this._repository);

  final NotificationRepository _repository;

  Future<TestNotificationEntity> call() => _repository.sendTest();
}
