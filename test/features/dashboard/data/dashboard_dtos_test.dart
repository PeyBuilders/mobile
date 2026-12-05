import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/features/dashboard/data/dtos/dashboard_summary_response_dto.dart';
import 'package:pey_app/features/dashboard/domain/entities/alert_type.dart';

Map<String, dynamic> _summary({List<dynamic>? alerts, List<dynamic>? recent}) => {
  'date': '2026-12-08',
  'revenue': 345,
  'salesCount': 23,
  'yesterdayRevenue': 270.0,
  'yesterdaySalesCount': 18,
  'machine': {'online': true, 'lastSeenAt': '2026-12-08T13:04:55-06:00'},
  'alerts': ?alerts,
  'recentSales': ?recent,
};

void main() {
  test('alerta con type desconocido → AlertType.unknown', () {
    final entity = DashboardSummaryResponseDto.fromJson(
      _summary(
        alerts: [
          {'type': 'LOW_STOCK', 'laneId': 2, 'message': 'Carril 2: quedan 2'},
          {'type': 'NUEVA', 'message': 'x'},
          {'type': 'PAID_NOT_DELIVERED', 'saleId': 81, 'message': 'Pago de \$20 sin entregar'},
        ],
      ),
    ).toEntity();

    expect(entity.alerts.map((a) => a.type), [
      AlertType.lowStock,
      AlertType.unknown,
      AlertType.paidNotDelivered,
    ]);
    expect(entity.alerts.last.saleId, 81);
    expect(entity.revenue, 345.0);
    expect(entity.machine.online, isTrue);
  });

  test('summary sin alerts ni recentSales → listas vacías', () {
    final entity = DashboardSummaryResponseDto.fromJson(_summary()).toEntity();
    expect(entity.alerts, isEmpty);
    expect(entity.recentSales, isEmpty);
  });

  test('recentSales se parsean como ventas', () {
    final entity = DashboardSummaryResponseDto.fromJson(
      _summary(
        recent: [
          {
            'id': 1,
            'laneId': 1,
            'productName': 'Gomitas',
            'amount': 15,
            'status': 'DELIVERED',
            'createdAt': '2026-12-08T13:00:00Z',
          },
        ],
      ),
    ).toEntity();
    expect(entity.recentSales.single.productName, 'Gomitas');
  });
}
