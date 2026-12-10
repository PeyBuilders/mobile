import 'failures.dart';

/// Error del API. [status] es `null` cuando no hubo respuesta (sin conexión).
class ApiFailure extends Failure {
  const ApiFailure(super.message, {this.status, this.fieldErrors = const {}});

  final int? status;
  final Map<String, String> fieldErrors;
}
