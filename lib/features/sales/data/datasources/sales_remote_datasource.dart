import '../dtos/sale_response_dto.dart';

abstract class SalesRemoteDatasource {
  Future<List<SaleResponseDto>> getSales(DateTime date);
  Future<SaleResponseDto> getSale(int id);
  Future<SaleResponseDto> resolveSale(int id);
}
