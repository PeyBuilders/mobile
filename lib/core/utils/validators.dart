class Validators {
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Ingresa tu correo';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(value.trim())) return 'Correo inválido';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Ingresa tu contraseña';
    if (value.length < 6) return 'Mínimo 6 caracteres';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Ingresa tu nombre';
    return null;
  }

  static String? stock(String? value, int capacity) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Ingresa la cantidad';
    final number = int.tryParse(text);
    if (number == null) return 'Solo números enteros';
    if (number < 0 || number > capacity) return 'Entre 0 y $capacity';
    return null;
  }

  static String? price(String? value) {
    final text = value?.trim().replaceAll(',', '.') ?? '';
    if (text.isEmpty) return 'Ingresa el precio';
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(text)) return 'Precio inválido';
    if (RegExp(r'\.\d{3,}$').hasMatch(text)) return 'Máximo dos decimales';
    if (double.parse(text) <= 0) return 'El precio debe ser mayor a 0';
    return null;
  }

  static String? productName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Ingresa el nombre';
    return null;
  }

  /// Convierte un precio ya validado con [price]; acepta coma o punto decimal.
  static double parsePrice(String value) => double.parse(value.trim().replaceAll(',', '.'));
}
