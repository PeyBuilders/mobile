import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../../../core/shared/widgets/app_list_row.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/product_sales_entity.dart';
import '../viewmodels/product_sales_view_model.dart';

class ProductSalesPage extends StatelessWidget {
  const ProductSalesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductSalesViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Ventas por producto')),
      body: AppAsyncBody<List<ProductSalesEntity>>(
        viewModel: vm,
        builder: (products) => [
          if (products.isEmpty)
            const AppEmptyView(icon: Icons.bar_chart, message: 'Aún no hay ventas'),
          for (final product in products)
            AppListRow(
              icon: Icons.local_offer_outlined,
              title: product.productName,
              subtitle: Text(product.unitsSold == 1 ? '1 unidad' : '${product.unitsSold} unidades'),
              trailing: Text(
                Formatters.money(product.revenue),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }
}
