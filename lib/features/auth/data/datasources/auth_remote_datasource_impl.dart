import 'package:dio/dio.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/network/auth_refresh_interceptor.dart';
import '../dtos/login_request_dto.dart';
import '../dtos/register_request_dto.dart';
import '../dtos/user_response_dto.dart';
import 'auth_remote_datasource.dart';

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  final Dio _dio;
  AuthRemoteDatasourceImpl(this._dio);

  @override
  Future<UserResponseDto> login({
    required String email,
    required String password,
  }) async {
    try {
      final dto = LoginRequestDto(email: email, password: password);
      final response = await _dio.post('/auth/login', data: dto.toJson());
      return UserResponseDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw AuthFailure(
        e.response?.data?['message'] as String? ??
            e.message ??
            'Error al iniciar sesión',
      );
    }
  }

  @override
  Future<UserResponseDto> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final dto = RegisterRequestDto(name: name, email: email, password: password);
      final response = await _dio.post('/auth/register', data: dto.toJson());
      return UserResponseDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw AuthFailure(
        e.response?.data?['message'] as String? ??
            e.message ??
            'Error al registrarse',
      );
    }
  }

  @override
  Future<UserResponseDto?> getCurrentUser() async {
    try {
      final response = await _dio.get<dynamic>(
        '/auth/me',
        options: Options(extra: {AuthRefreshInterceptor.skipSessionExpiredKey: true}),
      );
      return UserResponseDto.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) return null;
      throw ServerFailure(e.message ?? 'No se pudo validar la sesión');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } on DioException catch (e) {
      throw ServerFailure(e.message ?? 'Error al cerrar sesión');
    }
  }
}
