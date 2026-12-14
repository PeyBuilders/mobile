import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../dtos/product_sales_response_dto.dart';
import 'product_sales_remote_datasource.dart';

class ProductSalesRemoteDatasourceImpl implements ProductSalesRemoteDatasource {
  ProductSalesRemoteDatasourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<ProductSalesResponseDto>> getProductSales(int machineId) => apiCall(() async {
    final response = await _dio.get<dynamic>('/dashboard/machines/$machineId/product-sales');
    return (response.data as List)
        .map((json) => ProductSalesResponseDto.fromJson(json as Map<String, dynamic>))
        .toList();
  });
}
