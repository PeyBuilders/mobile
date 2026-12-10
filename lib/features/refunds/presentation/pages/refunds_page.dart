import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/utils/validators.dart';
import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../../../core/shared/widgets/app_form_dialog.dart';
import '../../../../core/shared/widgets/app_form_field.dart';
import '../../domain/entities/refund_entity.dart';
import '../../domain/entities/refund_status.dart';
import '../components/refund_card.dart';
import '../viewmodels/refunds_view_model.dart';

class RefundsPage extends StatelessWidget {
  const RefundsPage({super.key});

  Future<void> _register(BuildContext context, RefundsViewModel vm, RefundEntity refund) =>
      AppFormDialog.show(
        context,
        title: 'Registrar devolución',
        viewModel: vm,
        fields: [
          AppFormField(
            name: 'reference',
            label: 'Clave de rastreo SPEI',
            helper: 'Haz primero la transferencia en tu banco',
            maxLength: 100,
            validator: (value, _) => Validators.trackingKey(value),
          ),
        ],
        onSubmit: (values) => vm.register(refund.paymentId, values['reference']!),
      );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RefundsViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Devoluciones')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<RefundStatus>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: RefundStatus.pending, label: Text('Por devolver')),
                ButtonSegment(value: RefundStatus.review, label: Text('A revisar')),
                ButtonSegment(value: RefundStatus.done, label: Text('Hechas')),
              ],
              selected: {vm.filter},
              onSelectionChanged: (selected) => vm.setFilter(selected.first),
            ),
          ),
          Expanded(
            child: AppAsyncBody<List<RefundEntity>>(
              viewModel: vm,
              builder: (_) => [
                if (vm.refunds.isEmpty)
                  const AppEmptyView(icon: Icons.currency_exchange, message: 'Nada por aquí'),
                for (final refund in vm.refunds) ...[
                  RefundCard(
                    key: ValueKey(refund.paymentId),
                    refund: refund,
                    onRegister: refund.status != RefundStatus.done && vm.canSubmit
                        ? () => _register(context, vm, refund)
                        : null,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
