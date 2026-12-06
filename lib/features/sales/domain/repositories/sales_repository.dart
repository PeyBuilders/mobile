import '../entities/sale_entity.dart';

abstract class SalesRepository {
  Future<List<SaleEntity>> getSales(DateTime date);
  Future<SaleEntity> getSale(int id);
  Future<SaleEntity> resolveSale(int id);
}
