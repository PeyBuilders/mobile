import '../../../../core/fake/fake_machine_store.dart';
import '../dtos/sale_response_dto.dart';
import 'sales_remote_datasource.dart';

class SalesFakeDatasourceImpl implements SalesRemoteDatasource {
  final FakeMachineStore _store;
  SalesFakeDatasourceImpl(this._store);

  @override
  Future<List<SaleResponseDto>> getSales(DateTime date) async =>
      _store.sales(date).map(SaleResponseDto.fromJson).toList();

  @override
  Future<SaleResponseDto> getSale(int id) async => SaleResponseDto.fromJson(_store.sale(id));

  @override
  Future<SaleResponseDto> resolveSale(int id) async =>
      SaleResponseDto.fromJson(_store.resolveSale(id));
}
