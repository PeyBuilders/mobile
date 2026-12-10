import 'package:material_ui/material_ui.dart';

import '../../../../core/shared/widgets/app_divided.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/shared/widgets/app_info_row.dart';
import '../../domain/entities/refund_entity.dart';

class RefundCard extends StatelessWidget {
  const RefundCard({super.key, required this.refund, this.onRegister});

  final RefundEntity refund;

  /// `null` si ya está devuelto.
  final VoidCallback? onRegister;

  static const Map<String, String> _outcomes = {
    'APPLIED': 'Cobrado sin entregar',
    'LATE': 'Pago tardío',
    'DUPLICATE': 'Pago duplicado',
    'AMOUNT_MISMATCH': 'Monto distinto',
  };

  @override
  Widget build(BuildContext context) {
    return AppDivided(
      padding: 14,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.currency_exchange, color: AppColors.warning, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _outcomes[refund.outcome] ?? refund.outcome,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppInfoRow(label: 'Monto', value: Formatters.money(refund.amount)),
          AppInfoRow(label: 'Venta', value: '${refund.saleId} · carril ${refund.laneNumber}'),
          if (refund.paidAt != null)
            AppInfoRow(label: 'Pagado', value: Formatters.dateTime(refund.paidAt!)),
          if (refund.trackingKey != null)
            AppInfoRow(label: 'Rastreo del pago', value: refund.trackingKey!),
          if (refund.refundedAt != null)
            AppInfoRow(label: 'Devuelto', value: Formatters.dateTime(refund.refundedAt!)),
          if (refund.reference != null)
            AppInfoRow(label: 'SPEI de devolución', value: refund.reference!),
          if (onRegister != null) ...[
            const SizedBox(height: 8),
            FilledButton(onPressed: onRegister, child: const Text('Registrar devolución')),
          ],
        ],
      ),
    );
  }
}
