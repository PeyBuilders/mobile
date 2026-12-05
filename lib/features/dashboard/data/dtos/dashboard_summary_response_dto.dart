import '../../../../core/utils/json_reader.dart';
import '../../../sales/data/dtos/sale_response_dto.dart';
import '../../domain/entities/dashboard_summary_entity.dart';
import 'alert_response_dto.dart';
import 'machine_status_response_dto.dart';

class DashboardSummaryResponseDto {
  final DateTime date;
  final double revenue;
  final int salesCount;
  final double yesterdayRevenue;
  final int yesterdaySalesCount;
  final MachineStatusResponseDto machine;
  final List<AlertResponseDto> alerts;
  final List<SaleResponseDto> recentSales;

  const DashboardSummaryResponseDto({
    required this.date,
    required this.revenue,
    required this.salesCount,
    required this.yesterdayRevenue,
    required this.yesterdaySalesCount,
    required this.machine,
    required this.alerts,
    required this.recentSales,
  });

  factory DashboardSummaryResponseDto.fromJson(Map<String, dynamic> json) =>
      DashboardSummaryResponseDto(
        date: DateTime.parse(json['date'] as String),
        revenue: JsonReader.toDouble(json['revenue']),
        salesCount: json['salesCount'] as int,
        yesterdayRevenue: JsonReader.toDouble(json['yesterdayRevenue'] ?? 0),
        yesterdaySalesCount: json['yesterdaySalesCount'] as int? ?? 0,
        machine: MachineStatusResponseDto.fromJson(
          json['machine'] as Map<String, dynamic>? ?? const {},
        ),
        alerts: (json['alerts'] as List? ?? const [])
            .map((e) => AlertResponseDto.fromJson(e as Map<String, dynamic>))
            .toList(),
        recentSales: (json['recentSales'] as List? ?? const [])
            .map((e) => SaleResponseDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  DashboardSummaryEntity toEntity() => DashboardSummaryEntity(
        date: date,
        revenue: revenue,
        salesCount: salesCount,
        yesterdayRevenue: yesterdayRevenue,
        yesterdaySalesCount: yesterdaySalesCount,
        machine: machine.toEntity(),
        alerts: alerts.map((a) => a.toEntity()).toList(),
        recentSales: recentSales.map((s) => s.toEntity()).toList(),
      );
}
