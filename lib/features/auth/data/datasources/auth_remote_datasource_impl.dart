import 'package:dio/dio.dart';

import '../../../../core/errors/failures.dart';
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
  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } on DioException catch (e) {
      throw ServerFailure(e.message ?? 'Error al cerrar sesión');
    }
  }
}
