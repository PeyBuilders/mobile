import '../dtos/sale_response_dto.dart';

abstract class SalesRemoteDatasource {
  Future<List<SaleResponseDto>> getSales(int machineId, {int limit = 200});
}
