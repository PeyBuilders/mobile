import '../repositories/product_repository.dart';

class SetProductActiveUseCase {
  SetProductActiveUseCase(this._repository);

  final ProductRepository _repository;

  Future<void> call(int id, bool active) => _repository.setProductActive(id, active);
}
