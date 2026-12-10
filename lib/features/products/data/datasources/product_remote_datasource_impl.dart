import 'package:dio/dio.dart';

import '../../../../core/network/api_call.dart';
import '../dtos/product_request_dto.dart';
import '../dtos/product_response_dto.dart';
import 'product_remote_datasource.dart';

class ProductRemoteDatasourceImpl implements ProductRemoteDatasource {
  ProductRemoteDatasourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<List<ProductResponseDto>> getProducts() => apiCall(() async {
    final response = await _dio.get<dynamic>('/products');
    return (response.data as List)
        .map((json) => ProductResponseDto.fromJson(json as Map<String, dynamic>))
        .toList();
  });

  @override
  Future<void> saveProduct(Map<String, String> values, {int? id}) => apiCall(() async {
    final data = ProductRequestDto(
      name: values['name']!,
      description: values['description'] ?? '',
      imageUrl: values['imageUrl'] ?? '',
    ).toJson();
    if (id == null) {
      await _dio.post<dynamic>('/products', data: data);
    } else {
      await _dio.put<dynamic>('/products/$id', data: data);
    }
  });

  @override
  Future<void> setProductActive(int id, bool active) => apiCall(() async {
    await _dio.post<dynamic>('/products/$id/${active ? 'activate' : 'deactivate'}');
  });

  @override
  Future<void> deleteProduct(int id) => apiCall(() async {
    await _dio.delete<dynamic>('/products/$id');
  });
}
