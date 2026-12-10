import '../repositories/product_repository.dart';

class SaveProductUseCase {
  SaveProductUseCase(this._repository);

  final ProductRepository _repository;

  Future<void> call(Map<String, String> values, {int? id}) =>
      _repository.saveProduct(values, id: id);
}
