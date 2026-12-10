import '../../domain/entities/sale_entity.dart';
import '../../domain/repositories/sales_repository.dart';
import '../datasources/sales_remote_datasource.dart';

class SalesRepositoryImpl implements SalesRepository {
  SalesRepositoryImpl(this._datasource);

  final SalesRemoteDatasource _datasource;

  @override
  Future<List<SaleEntity>> getSales(int machineId, {int limit = 200}) async =>
      (await _datasource.getSales(machineId, limit: limit)).map((dto) => dto.toEntity()).toList();
}
