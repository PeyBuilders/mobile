class NotificationSettingsEntity {
  const NotificationSettingsEntity({required this.notifyEmail, this.telegramChatId});

  final bool notifyEmail;
  final String? telegramChatId;
}
