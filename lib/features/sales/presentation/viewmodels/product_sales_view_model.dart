import '../../../../core/shared/viewmodels/polling_view_model.dart';
import '../../domain/entities/product_sales_entity.dart';
import '../../domain/usecases/get_product_sales_usecase.dart';

class ProductSalesViewModel extends PollingViewModel<List<ProductSalesEntity>> {
  ProductSalesViewModel({required GetProductSalesUseCase getProductSales, required this.machineId})
    : _getProductSales = getProductSales;

  final GetProductSalesUseCase _getProductSales;
  final int machineId;

  @override
  Future<List<ProductSalesEntity>> fetch() async =>
      (await _getProductSales(machineId))..sort((a, b) => b.unitsSold.compareTo(a.unitsSold));
}
