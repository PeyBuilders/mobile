import '../repositories/profile_repository.dart';

class UpdateNameUseCase {
  UpdateNameUseCase(this._repository);

  final ProfileRepository _repository;

  Future<void> call(Map<String, String> values) => _repository.updateName(values);
}
