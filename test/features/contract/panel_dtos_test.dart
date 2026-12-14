import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/core/utils/money.dart';
import 'package:pey_app/features/machines/data/dtos/machine_viewer_response_dto.dart';
import 'package:pey_app/features/sales/data/dtos/product_sales_response_dto.dart';
import 'package:pey_app/features/sales/data/dtos/sale_response_dto.dart';
import 'package:pey_app/features/sales/domain/entities/sale_status.dart';

/// JSON con la forma de los `*Response` de `api_pey`.
void main() {
  test('ventas por producto', () {
    final product = ProductSalesResponseDto.fromJson({
      'productId': 1,
      'productName': 'Agua',
      'unitsSold': 12,
      'revenue': 186.00,
    }).toEntity();
    expect(product.unitsSold, 12);
    expect(product.revenue, const Money(18600));
  });

  test('acceso de jurado', () {
    final viewer = MachineViewerResponseDto.fromJson({
      'userId': 3,
      'email': 'jurado@correo.com',
      'createdAt': '2026-12-14T10:00:00',
    }).toEntity();
    expect(viewer.userId, 3);
  });

  test('venta cancelada', () {
    final sale = SaleResponseDto.fromJson({
      'saleId': 5,
      'laneNumber': 2,
      'productName': 'Papas',
      'amount': 18.5,
      'status': 'CANCELLED',
      'createdAt': '2026-12-14T10:00:00',
      'closedAt': '2026-12-14T10:01:00',
    }).toEntity();
    expect(sale.status, SaleStatus.cancelled);
  });
}
