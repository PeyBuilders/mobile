import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../../../core/shared/widgets/app_list_row.dart';
import '../../domain/entities/sale_entity.dart';
import '../components/sale_card.dart';
import '../viewmodels/sales_view_model.dart';

class SalesPage extends StatelessWidget {
  const SalesPage({super.key, required this.onOpenSale, required this.onOpenProducts});

  final void Function(SaleEntity sale) onOpenSale;
  final VoidCallback onOpenProducts;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SalesViewModel>();
    return AppAsyncBody<List<SaleEntity>>(
      viewModel: vm,
      loadingLabel: 'Cargando ventas',
      builder: (sales) => [
        AppListRow(
          icon: Icons.bar_chart,
          title: 'Ventas por producto',
          trailing: const Icon(Icons.chevron_right),
          onTap: onOpenProducts,
        ),
        if (sales.isEmpty)
          const AppEmptyView(icon: Icons.receipt_long_outlined, message: 'Aún no hay ventas'),
        for (final sale in sales) ...[
          SaleCard(key: ValueKey(sale.id), sale: sale, onTap: () => onOpenSale(sale)),
        ],
      ],
    );
  }
}
