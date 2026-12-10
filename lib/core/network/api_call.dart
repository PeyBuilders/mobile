import 'package:dio/dio.dart';

import '../errors/api_failure.dart';

/// Ejecuta una petición y convierte los errores de Dio en [ApiFailure].
Future<T> apiCall<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (e) {
    throw _toFailure(e);
  }
}

ApiFailure _toFailure(DioException e) {
  final response = e.response;
  if (response == null) return const ApiFailure('Sin conexión');
  final status = response.statusCode;
  final data = response.data;
  final body = data is Map ? data : const <String, dynamic>{};
  final errors = body['errors'];
  final message = status == 500
      ? 'Error del servidor. Inténtalo de nuevo.'
      : body['message'] as String? ??
            (status == 404 ? 'No encontrado' : 'No se pudo completar la operación');
  return ApiFailure(
    message,
    status: status,
    fieldErrors: errors is Map ? errors.map((key, value) => MapEntry('$key', '$value')) : const {},
  );
}
