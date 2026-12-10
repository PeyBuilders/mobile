import 'package:material_ui/material_ui.dart';

/// Descripción de un campo de `AppFormDialog`. [name] es el del API, para
/// mostrar bajo el campo el error que mande el servidor.
class AppFormField {
  const AppFormField({
    required this.name,
    required this.label,
    this.initial = '',
    this.validator,
    this.keyboardType = TextInputType.text,
    this.helper,
    this.options,
    this.maxLength,
  });

  final String name;
  final String label;
  final String initial;
  final String? Function(String? value, Map<String, String> values)? validator;
  final TextInputType keyboardType;
  final String? helper;

  /// Si se da, el campo es una lista desplegable de valor → texto.
  final Map<String, String>? options;
  final int? maxLength;
}
