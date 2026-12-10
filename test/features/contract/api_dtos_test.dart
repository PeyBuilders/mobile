import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/core/utils/money.dart';
import 'package:pey_app/features/dashboard/data/dtos/daily_sales_response_dto.dart';
import 'package:pey_app/features/inventory/data/dtos/lane_stock_response_dto.dart';
import 'package:pey_app/features/inventory/domain/entities/stock_status.dart';
import 'package:pey_app/features/machines/data/dtos/dashboard_machine_response_dto.dart';
import 'package:pey_app/features/refunds/data/dtos/refund_response_dto.dart';
import 'package:pey_app/features/refunds/domain/entities/refund_status.dart';
import 'package:pey_app/features/sales/data/dtos/sale_response_dto.dart';
import 'package:pey_app/features/sales/domain/entities/sale_status.dart';

/// JSON con la forma de los `*Response` de `api_pey`.
void main() {
  test('venta: fechas sin zona tal cual y entrega solo si se entregó', () {
    final json = {
      'saleId': 5,
      'laneNumber': 2,
      'productName': 'Papas',
      'amount': 18.5,
      'status': 'DELIVERED',
      'createdAt': '2026-12-07T10:00:00',
      'paidAt': '2026-12-07T10:00:20',
      'closedAt': '2026-12-07T10:00:30.123456',
      'pendingRefundCount': 0,
    };
    final sale = SaleResponseDto.fromJson(json).toEntity();
    expect(sale.amount, const Money(1850));
    expect(sale.createdAt, DateTime(2026, 12, 7, 10));
    expect(sale.deliveredAt, isNotNull);

    final expired = SaleResponseDto.fromJson({...json, 'status': 'EXPIRED'}).toEntity();
    expect(expired.deliveredAt, isNull);
    final late = SaleResponseDto.fromJson({...json, 'status': 'PAID_AFTER_EXPIRY'}).toEntity();
    expect(late.status, SaleStatus.paidAfterExpiry);
  });

  test('carril vacío sin producto ni precio', () {
    final lane = LaneStockResponseDto.fromJson({
      'laneId': 1,
      'laneNumber': 1,
      'productId': null,
      'productName': null,
      'price': null,
      'capacity': 10,
      'lowStockThreshold': 2,
      'enabled': true,
      'stock': 0,
      'reserved': 0,
      'available': 0,
      'status': 'EMPTY',
    }).toEntity();
    expect(lane.price, isNull);
    expect(lane.status, StockStatus.empty);
  });

  test('resumen del día', () {
    final day = DailySalesResponseDto.fromJson({
      'date': '2026-12-07',
      'attempts': 4,
      'paidCount': 3,
      'revenue': 52.0,
      'deliveredCount': 2,
      'deliveryFailedCount': 1,
      'expiredCount': 1,
      'paidAfterExpiryCount': 0,
      'pendingRefundCount': 1,
      'pendingRefundAmount': 15,
      'refundedCount': 0,
      'refundedAmount': 0,
    }).toEntity();
    expect(day.revenue, const Money(5200));
    expect(day.pendingRefundAmount, const Money(1500));
  });

  test('un rol que no es OWNER es de solo lectura', () {
    final machine = DashboardMachineResponseDto.fromJson({'id': 1, 'name': 'M1', 'role': 'VIEWER'})
        .toEntity();
    expect(machine.isOwner, isFalse);
  });

  test('devolución', () {
    final refund = RefundResponseDto.fromJson({
      'paymentId': 3,
      'saleId': 9,
      'laneNumber': 1,
      'outcome': 'LATE',
      'amount': 15.0,
      'status': 'PENDING',
    }).toEntity();
    expect(refund.status, RefundStatus.pending);
  });
}
