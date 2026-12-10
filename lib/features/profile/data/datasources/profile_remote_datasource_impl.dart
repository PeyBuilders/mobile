import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../dtos/profile_response_dto.dart';
import '../dtos/update_person_request_dto.dart';
import 'profile_remote_datasource.dart';

class ProfileRemoteDatasourceImpl implements ProfileRemoteDatasource {
  ProfileRemoteDatasourceImpl(this._dio, {Future<void> Function()? clearSession})
    : _clearSession = clearSession;

  final Dio _dio;
  final Future<void> Function()? _clearSession;

  @override
  Future<ProfileResponseDto> getProfile() => apiCall(() async {
    final response = await _dio.get<dynamic>('/auth/me');
    return ProfileResponseDto.fromJson(response.data as Map<String, dynamic>);
  });

  @override
  Future<void> updateName(Map<String, String> values) => apiCall(() async {
    final dto = UpdatePersonRequestDto(
      name: values['name']!,
      secondName: values['secondName'] ?? '',
      lastName: values['lastName']!,
      secondLastName: values['secondLastName'] ?? '',
    );
    await _dio.put<dynamic>('/peoples/me', data: dto.toJson());
  });

  @override
  Future<void> updateEmail(String email) => apiCall(() async {
    await _dio.put<dynamic>('/users/me', data: {'email': email});
  });

  @override
  Future<void> deleteAccount() => apiCall(() async {
    await _dio.delete<dynamic>('/peoples/me');
    await _clearSession?.call();
  });
}
