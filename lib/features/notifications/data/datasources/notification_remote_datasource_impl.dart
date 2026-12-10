import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../dtos/notification_settings_response_dto.dart';
import '../dtos/test_notification_response_dto.dart';
import 'notification_remote_datasource.dart';

class NotificationRemoteDatasourceImpl implements NotificationRemoteDatasource {
  NotificationRemoteDatasourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<NotificationSettingsResponseDto> getSettings() => apiCall(() async {
    final response = await _dio.get<dynamic>('/notifications/settings');
    return NotificationSettingsResponseDto.fromJson(response.data as Map<String, dynamic>);
  });

  @override
  Future<void> saveSettings(bool notifyEmail, String telegramChatId) => apiCall(() async {
    await _dio.put<dynamic>(
      '/notifications/settings',
      data: {'notifyEmail': notifyEmail, 'telegramChatId': telegramChatId},
    );
  });

  @override
  Future<TestNotificationResponseDto> sendTest() => apiCall(() async {
    final response = await _dio.post<dynamic>('/notifications/test');
    return TestNotificationResponseDto.fromJson(response.data as Map<String, dynamic>);
  });
}
