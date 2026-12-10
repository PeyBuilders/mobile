import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase {
  final AuthRepository _repository;
  RegisterUseCase(this._repository);

  Future<UserEntity> call({
    required String name,
    String? secondName,
    required String lastName,
    String? secondLastName,
    required String email,
    required String password,
  }) {
    return _repository.register(
      name: name,
      secondName: secondName,
      lastName: lastName,
      secondLastName: secondLastName,
      email: email,
      password: password,
    );
  }
}
