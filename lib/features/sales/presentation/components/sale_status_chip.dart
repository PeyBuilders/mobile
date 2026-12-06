import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/sale_entity.dart';
import '../../domain/entities/sale_status.dart';

class SaleStatusChip extends StatelessWidget {
  const SaleStatusChip({super.key, required this.sale});

  final SaleEntity sale;

  (String, Color, Color) get _style => switch (sale.status) {
    SaleStatus.delivered => ('Entregada', AppColors.success, AppColors.successContainer),
    SaleStatus.paid => ('Pagada', AppColors.ink, AppColors.neutralContainer),
    SaleStatus.failed when sale.needsAttention => (
      'Pagada sin entregar',
      AppColors.danger,
      AppColors.dangerContainer,
    ),
    SaleStatus.failed => ('Atendida', AppColors.inkMuted, AppColors.neutralContainer),
    SaleStatus.expired => ('Vencida', AppColors.inkMuted, AppColors.neutralContainer),
    SaleStatus.created ||
    SaleStatus.qrShown => ('En proceso', AppColors.warning, AppColors.warningContainer),
    SaleStatus.unknown => ('Desconocido', AppColors.inkMuted, AppColors.neutralContainer),
  };

  @override
  Widget build(BuildContext context) {
    final (label, fg, bg) = _style;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
