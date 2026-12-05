import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/features/sales/data/dtos/sale_response_dto.dart';
import 'package:pey_app/features/sales/domain/entities/sale_status.dart';

Map<String, dynamic> _json({String status = 'PAID', Object amount = 20.0}) => {
      'id': 81,
      'laneId': 2,
      'productName': 'Papas',
      'amount': amount,
      'status': status,
      'createdAt': '2026-12-08T13:01:10-06:00',
      'paidAt': '2026-12-08T13:01:40-06:00',
      'deliveredAt': null,
      'codiReference': 'ABC123',
    };

void main() {
  test('status "PAID" → SaleStatus.paid; "ALGO_NUEVO" → SaleStatus.unknown', () {
    expect(SaleResponseDto.fromJson(_json()).toEntity().status, SaleStatus.paid);
    expect(
      SaleResponseDto.fromJson(_json(status: 'ALGO_NUEVO')).toEntity().status,
      SaleStatus.unknown,
    );
    expect(
      SaleResponseDto.fromJson(_json(status: 'QR_SHOWN')).toEntity().status,
      SaleStatus.qrShown,
    );
  });

  test('fechas con zona se convierten a local y deliveredAt null se respeta', () {
    final sale = SaleResponseDto.fromJson(_json()).toEntity();
    expect(sale.createdAt.isUtc, isFalse);
    expect(sale.createdAt.toUtc(), DateTime.utc(2026, 12, 8, 19, 1, 10));
    expect(sale.deliveredAt, isNull);
    expect(sale.resolvedAt, isNull);
  });

  test('amount entero 20 se lee como 20.0', () {
    expect(SaleResponseDto.fromJson(_json(amount: 20)).toEntity().amount, 20.0);
  });

  test('needsAttention solo con failed sin resolver', () {
    final failed = SaleResponseDto.fromJson(_json(status: 'FAILED')).toEntity();
    expect(failed.needsAttention, isTrue);
    final resolved = SaleResponseDto.fromJson(
      {..._json(status: 'FAILED'), 'resolvedAt': '2026-12-08T14:00:00-06:00'},
    ).toEntity();
    expect(resolved.needsAttention, isFalse);
  });
}
