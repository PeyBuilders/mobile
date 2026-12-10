import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../core/shared/widgets/app_list_row.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/shared/widgets/app_async_body.dart';
import '../../../../core/shared/widgets/app_chip.dart';
import '../../../../core/shared/widgets/app_dialogs.dart';
import '../../../../core/shared/widgets/app_empty_view.dart';
import '../../../../core/shared/widgets/app_form_dialog.dart';
import '../../../../core/shared/widgets/app_form_field.dart';
import '../../domain/entities/product_entity.dart';
import '../viewmodels/products_view_model.dart';

class ProductsPage extends StatelessWidget {
  const ProductsPage({super.key});

  Future<void> _form(BuildContext context, ProductsViewModel vm, [ProductEntity? product]) =>
      AppFormDialog.show(
        context,
        title: product == null ? 'Nuevo producto' : 'Editar producto',
        viewModel: vm,
        fields: [
          AppFormField(
            name: 'name',
            label: 'Nombre',
            initial: product?.name ?? '',
            maxLength: 100,
            validator: (value, _) => Validators.productName(value),
          ),
          AppFormField(
            name: 'description',
            label: 'Descripción (opcional)',
            initial: product?.description ?? '',
            maxLength: 255,
          ),
          AppFormField(
            name: 'imageUrl',
            label: 'URL de imagen (opcional)',
            initial: product?.imageUrl ?? '',
            keyboardType: TextInputType.url,
            validator: (value, _) => Validators.imageUrl(value),
          ),
        ],
        onSubmit: (values) => vm.save(values, id: product?.id),
      );

  Future<void> _run(
    BuildContext context,
    ProductsViewModel vm,
    Future<bool> Function() action,
  ) async {
    if (!await action() && context.mounted) {
      showAppMessage(context, vm.submitError ?? 'No se pudo guardar');
    }
  }

  Future<void> _delete(BuildContext context, ProductsViewModel vm, ProductEntity product) async {
    final ok = await confirmAppAction(
      context,
      title: 'Borrar ${product.name}',
      message: 'Si está en un carril o tiene ventas no se puede borrar; desactívalo.',
      confirmLabel: 'Borrar',
    );
    if (ok && context.mounted) await _run(context, vm, () => vm.delete(product.id));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductsViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: vm.canSubmit ? () => _form(context, vm) : null,
        icon: const Icon(Icons.add),
        label: const Text('Crear'),
      ),
      body: AppAsyncBody<List<ProductEntity>>(
        viewModel: vm,
        builder: (products) => [
          if (products.isEmpty)
            const AppEmptyView(icon: Icons.fastfood_outlined, message: 'Aún no tienes productos'),
          for (final product in products)
            AppListRow(
              icon: Icons.fastfood_outlined,
              color: product.active ? AppColors.warning : AppColors.inkMuted,
              title: product.name,
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (product.description != null) Text(product.description!),
                  if (!product.active) const AppChip(label: 'Desactivado'),
                ],
              ),
              trailing: PopupMenuButton<VoidCallback>(
                tooltip: 'Opciones de ${product.name}',
                enabled: vm.canSubmit,
                onSelected: (action) => action(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: () => _form(context, vm, product),
                    child: const Text('Editar'),
                  ),
                  PopupMenuItem(
                    value: () => _run(context, vm, () => vm.setActive(product.id, !product.active)),
                    child: Text(product.active ? 'Desactivar' : 'Activar'),
                  ),
                  PopupMenuItem(
                    value: () => _delete(context, vm, product),
                    child: const Text('Borrar'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
