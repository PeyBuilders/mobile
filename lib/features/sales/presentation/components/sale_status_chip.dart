import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/shared/widgets/app_chip.dart';
import '../../domain/entities/sale_status.dart';

class SaleStatusChip extends StatelessWidget {
  const SaleStatusChip({super.key, required this.status});

  final SaleStatus status;

  static (String, Color, Color) styleOf(SaleStatus status) => switch (status) {
    SaleStatus.delivered => ('Entregada', AppColors.success, AppColors.successContainer),
    SaleStatus.paid => ('Pagada, entregando', AppColors.info, AppColors.infoContainer),
    SaleStatus.created ||
    SaleStatus.qrShown => ('Esperando pago', AppColors.inkMuted, AppColors.neutralContainer),
    SaleStatus.expired => ('Vencida', AppColors.inkMuted, AppColors.neutralContainer),
    SaleStatus.cancelled => ('Cancelada', AppColors.inkMuted, AppColors.neutralContainer),
    SaleStatus.deliveryFailed => (
      'Pagada sin entregar (revisar)',
      AppColors.danger,
      AppColors.dangerContainer,
    ),
    SaleStatus.paidAfterExpiry => (
      'Pago tardío: devolución pendiente',
      AppColors.warning,
      AppColors.warningContainer,
    ),
    SaleStatus.unknown => ('Desconocido', AppColors.inkMuted, AppColors.neutralContainer),
  };

  @override
  Widget build(BuildContext context) {
    final (label, color, background) = styleOf(status);
    return AppChip(label: label, color: color, background: background);
  }
}
