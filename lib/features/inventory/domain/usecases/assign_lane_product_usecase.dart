import '../../../../core/utils/money.dart';
import '../repositories/lane_repository.dart';

class AssignLaneProductUseCase {
  AssignLaneProductUseCase(this._repository);

  final LaneRepository _repository;

  Future<void> call(int machineId, int laneId, int productId, Money price) =>
      _repository.assignProduct(machineId, laneId, productId, price);
}
