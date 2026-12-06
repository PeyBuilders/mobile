import '../../domain/entities/sale_entity.dart';
import '../../domain/repositories/sales_repository.dart';
import '../datasources/sales_remote_datasource.dart';

class SalesRepositoryImpl implements SalesRepository {
  final SalesRemoteDatasource _datasource;
  SalesRepositoryImpl(this._datasource);

  @override
  Future<List<SaleEntity>> getSales(DateTime date) async {
    final dtos = await _datasource.getSales(date);
    return dtos.map((dto) => dto.toEntity()).toList();
  }

  @override
  Future<SaleEntity> getSale(int id) async => (await _datasource.getSale(id)).toEntity();

  @override
  Future<SaleEntity> resolveSale(int id) async => (await _datasource.resolveSale(id)).toEntity();
}
