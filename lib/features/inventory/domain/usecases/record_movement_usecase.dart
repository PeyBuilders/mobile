import '../entities/movement_type.dart';
import '../repositories/inventory_repository.dart';

class RecordMovementUseCase {
  RecordMovementUseCase(this._repository);

  final InventoryRepository _repository;

  Future<void> call(int machineId, int laneId, MovementType type, int quantity, String reason) =>
      _repository.recordMovement(machineId, laneId, type, quantity, reason);
}
