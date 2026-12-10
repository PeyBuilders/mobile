import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<UserEntity> login({required String email, required String password});
  Future<UserEntity> register({
    required String name,
    String? secondName,
    required String lastName,
    String? secondLastName,
    required String email,
    required String password,
  });

  /// Usuario de la sesión actual, o `null` si no hay sesión válida.
  Future<UserEntity?> getCurrentUser();
  Future<void> logout();
}
