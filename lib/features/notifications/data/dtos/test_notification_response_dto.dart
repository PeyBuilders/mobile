import '../../domain/entities/test_notification_entity.dart';

class TestNotificationResponseDto {
  const TestNotificationResponseDto({required this.sent, required this.detail});

  factory TestNotificationResponseDto.fromJson(Map<String, dynamic> json) =>
      TestNotificationResponseDto(sent: json['sent'] as bool, detail: json['detail'] as String);

  final bool sent;
  final String detail;

  TestNotificationEntity toEntity() => TestNotificationEntity(sent: sent, detail: detail);
}
