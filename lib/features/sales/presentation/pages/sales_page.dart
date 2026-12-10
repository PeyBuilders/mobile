import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../domain/entities/sale_entity.dart';
import '../components/sale_card.dart';
import '../viewmodels/sales_view_model.dart';

class SalesPage extends StatelessWidget {
  const SalesPage({super.key, required this.onOpenSale});

  final void Function(SaleEntity sale) onOpenSale;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SalesViewModel>();
    return AppAsyncBody<List<SaleEntity>>(
      viewModel: vm,
      loadingLabel: 'Cargando ventas',
      builder: (sales) => [
        if (sales.isEmpty)
          const AppEmptyView(icon: Icons.receipt_long_outlined, message: 'Aún no hay ventas'),
        for (final sale in sales) ...[
          SaleCard(key: ValueKey(sale.id), sale: sale, onTap: () => onOpenSale(sale)),
        ],
      ],
    );
  }
}
