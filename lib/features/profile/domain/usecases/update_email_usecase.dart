import '../repositories/profile_repository.dart';

class UpdateEmailUseCase {
  UpdateEmailUseCase(this._repository);

  final ProfileRepository _repository;

  Future<void> call(String email) => _repository.updateEmail(email);
}
