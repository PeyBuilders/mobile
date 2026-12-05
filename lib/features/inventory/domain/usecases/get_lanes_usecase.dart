import '../entities/lane_entity.dart';
import '../repositories/inventory_repository.dart';

class GetLanesUseCase {
  final InventoryRepository _repository;
  GetLanesUseCase(this._repository);

  Future<List<LaneEntity>> call() => _repository.getLanes();
}
