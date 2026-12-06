import '../dtos/user_response_dto.dart';
import 'auth_remote_datasource.dart';

/// Sesión en memoria para correr la app sin backend (`USE_FAKE_DATA=true`).
class AuthFakeDatasourceImpl implements AuthRemoteDatasource {
  UserResponseDto? _current;

  @override
  Future<UserResponseDto> login({required String email, required String password}) async {
    return _current = UserResponseDto(id: '1', email: email, name: 'Dueño de prueba');
  }

  @override
  Future<UserResponseDto> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return _current = UserResponseDto(id: '1', email: email, name: name);
  }

  @override
  Future<UserResponseDto?> getCurrentUser() async => _current;

  @override
  Future<void> logout() async => _current = null;
}
