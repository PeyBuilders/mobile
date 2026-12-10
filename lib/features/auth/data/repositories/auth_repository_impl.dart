import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource _datasource;
  AuthRepositoryImpl(this._datasource);

  @override
  Future<UserEntity> login({required String email, required String password}) async {
    final dto = await _datasource.login(email: email, password: password);
    return dto.toEntity();
  }

  @override
  Future<UserEntity> register({
    required String name,
    String? secondName,
    required String lastName,
    String? secondLastName,
    required String email,
    required String password,
  }) async {
    final dto = await _datasource.register(
      name: name,
      secondName: secondName,
      lastName: lastName,
      secondLastName: secondLastName,
      email: email,
      password: password,
    );
    return dto.toEntity();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final dto = await _datasource.getCurrentUser();
    return dto?.toEntity();
  }

  @override
  Future<void> logout() => _datasource.logout();
}
