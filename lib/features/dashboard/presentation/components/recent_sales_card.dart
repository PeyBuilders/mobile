import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../sales/domain/entities/sale_entity.dart';
import '../../../sales/presentation/components/sale_card.dart';

class RecentSalesCard extends StatelessWidget {
  const RecentSalesCard({
    super.key,
    required this.sales,
    required this.onOpenSale,
    required this.onOpenSales,
  });

  final List<SaleEntity> sales;
  final void Function(int saleId) onOpenSale;
  final VoidCallback onOpenSales;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 4, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Últimas ventas',
                    style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(onPressed: onOpenSales, child: const Text('Ver todas')),
              ],
            ),
          ),
          if (sales.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Text(
                'Aún no hay ventas hoy',
                style: text.bodyMedium?.copyWith(color: AppColors.inkMuted),
              ),
            )
          else
            for (final (index, sale) in sales.indexed) ...[
              if (index > 0) const Divider(indent: 16, endIndent: 16),
              SaleCard(key: ValueKey(sale.id), sale: sale, onTap: () => onOpenSale(sale.id)),
            ],
        ],
      ),
    );
  }
}
