import '../../domain/entities/notification_settings_entity.dart';

class NotificationSettingsResponseDto {
  const NotificationSettingsResponseDto({required this.notifyEmail, this.telegramChatId});

  factory NotificationSettingsResponseDto.fromJson(Map<String, dynamic> json) =>
      NotificationSettingsResponseDto(
        notifyEmail: json['notifyEmail'] as bool,
        telegramChatId: json['telegramChatId'] as String?,
      );

  final bool notifyEmail;
  final String? telegramChatId;

  NotificationSettingsEntity toEntity() =>
      NotificationSettingsEntity(notifyEmail: notifyEmail, telegramChatId: telegramChatId);
}
