import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/features/sales/data/datasources/sales_remote_datasource.dart';
import 'package:pey_app/features/sales/data/dtos/sale_response_dto.dart';
import 'package:pey_app/features/sales/data/repositories/sales_repository_impl.dart';
import 'package:pey_app/features/sales/domain/entities/sale_status.dart';

SaleResponseDto _dto(int id, String status) => SaleResponseDto.fromJson({
      'id': id,
      'laneId': 1,
      'productName': 'Gomitas',
      'amount': 15,
      'status': status,
      'createdAt': '2026-12-08T13:00:00Z',
    });

class _FakeDatasource implements SalesRemoteDatasource {
  DateTime? requestedDate;

  @override
  Future<List<SaleResponseDto>> getSales(DateTime date) async {
    requestedDate = date;
    return [_dto(1, 'DELIVERED'), _dto(2, 'EXPIRED')];
  }

  @override
  Future<SaleResponseDto> getSale(int id) async => _dto(id, 'FAILED');

  @override
  Future<SaleResponseDto> resolveSale(int id) async => _dto(id, 'FAILED');
}

void main() {
  test('repositorio mapea DTOs a entidades', () async {
    final ds = _FakeDatasource();
    final sales = await SalesRepositoryImpl(ds).getSales(DateTime(2026, 12, 8));

    expect(ds.requestedDate, DateTime(2026, 12, 8));
    expect(sales.map((s) => s.status), [SaleStatus.delivered, SaleStatus.expired]);
    expect((await SalesRepositoryImpl(ds).getSale(9)).id, 9);
  });
}
