import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/usecases/get_products_usecase.dart';
import '../../domain/usecases/save_product_usecase.dart';
import '../../domain/usecases/set_product_active_usecase.dart';
import '../../domain/usecases/delete_product_usecase.dart';

class ProductsViewModel extends PollingViewModel<List<ProductEntity>> {
  ProductsViewModel({
    required GetProductsUseCase getProducts,
    required SaveProductUseCase saveProduct,
    required SetProductActiveUseCase setProductActive,
    required DeleteProductUseCase deleteProduct,
  }) : _getProducts = getProducts,
       _saveProduct = saveProduct,
       _setProductActive = setProductActive,
       _deleteProduct = deleteProduct;

  final GetProductsUseCase _getProducts;
  final SaveProductUseCase _saveProduct;
  final SetProductActiveUseCase _setProductActive;
  final DeleteProductUseCase _deleteProduct;

  @override
  Future<List<ProductEntity>> fetch() => _getProducts();

  Future<bool> save(Map<String, String> values, {int? id}) =>
      submit(() => _saveProduct(values, id: id));

  Future<bool> setActive(int id, bool active) => submit(() => _setProductActive(id, active));

  Future<bool> delete(int id) => submit(() => _deleteProduct(id));
}
