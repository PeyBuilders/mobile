class Validators {
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Ingresa tu correo';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(value.trim())) return 'Correo inválido';
    return null;
  }

  /// Inicio de sesión: la longitud la valida el servidor.
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Ingresa tu contraseña';
    return null;
  }

  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) return 'Ingresa tu contraseña';
    if (value.length < 8) return 'Mínimo 8 caracteres';
    if (value.length > 128) return 'Máximo 128 caracteres';
    return null;
  }

  static String? name(String? value) => _required(value, 'Ingresa tu nombre');

  static String? lastName(String? value) => _required(value, 'Ingresa tu apellido');

  static String? machineName(String? value) => _required(value, 'Ingresa el nombre');

  static String? productName(String? value) => _required(value, 'Ingresa el nombre');

  static String? trackingKey(String? value) => _required(value, 'Ingresa la clave de rastreo SPEI');

  static String? imageUrl(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty || RegExp(r'^https?://\S+$').hasMatch(text)) return null;
    return 'Debe ser una URL http o https';
  }

  static String? telegramChatId(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty || RegExp(r'^-?\d+$').hasMatch(text)) return null;
    return 'Solo números (los grupos empiezan con -)';
  }

  static String? price(String? value) {
    final text = value?.trim().replaceAll(',', '.') ?? '';
    if (text.isEmpty) return 'Ingresa el precio';
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(text)) return 'Precio inválido';
    if (RegExp(r'\.\d{3,}$').hasMatch(text)) return 'Máximo dos decimales';
    if (double.parse(text) <= 0) return 'El precio debe ser mayor a 0';
    return null;
  }

  static String? laneNumber(String? value) => _integer(value, 1, 12);

  static String? capacity(String? value) => _integer(value, 1, 100);

  static String? threshold(String? value) => _integer(value, 0, 99);

  /// Cantidad de un movimiento. Solo el ajuste admite signo negativo.
  static String? quantity(String? value, {required bool signed}) {
    final number = int.tryParse(value?.trim() ?? '');
    if (signed) {
      if (number == null || number == 0 || number.abs() > 100) {
        return 'Entre -100 y 100, distinto de 0';
      }
      return null;
    }
    return _integer(value, 1, 100);
  }

  static String? _required(String? value, String message) =>
      value == null || value.trim().isEmpty ? message : null;

  static String? _integer(String? value, int min, int max) {
    final number = int.tryParse(value?.trim() ?? '');
    return number == null || number < min || number > max ? 'Entre $min y $max' : null;
  }
}
