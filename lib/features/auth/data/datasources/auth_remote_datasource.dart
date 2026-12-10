import '../dtos/user_response_dto.dart';

abstract class AuthRemoteDatasource {
  Future<UserResponseDto> login({required String email, required String password});
  Future<UserResponseDto> register({
    required String name,
    String? secondName,
    required String lastName,
    String? secondLastName,
    required String email,
    required String password,
  });

  /// `null` si no hay sesión válida.
  Future<UserResponseDto?> getCurrentUser();
  Future<void> logout();
}
