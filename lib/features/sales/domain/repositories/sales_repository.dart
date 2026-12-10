import '../entities/sale_entity.dart';

abstract class SalesRepository {
  Future<List<SaleEntity>> getSales(int machineId, {int limit = 200});
}
