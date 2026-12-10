import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/core/utils/validators.dart';

void main() {
  test('la contraseña nueva pide 8 caracteres; la de acceso solo que exista', () {
    expect(Validators.newPassword('1234567'), 'Mínimo 8 caracteres');
    expect(Validators.newPassword('12345678'), isNull);
    expect(Validators.password('123'), isNull);
  });

  test('la cantidad de un movimiento admite signo solo en ajustes', () {
    expect(Validators.quantity('-2', signed: true), isNull);
    expect(Validators.quantity('0', signed: true), isNotNull);
    expect(Validators.quantity('-2', signed: false), isNotNull);
    expect(Validators.quantity('8', signed: false), isNull);
  });

  test('price rechaza cero y tres decimales; acepta coma decimal', () {
    expect(Validators.price(''), 'Ingresa el precio');
    expect(Validators.price('0'), 'El precio debe ser mayor a 0');
    expect(Validators.price('abc'), 'Precio inválido');
    expect(Validators.price('12.555'), 'Máximo dos decimales');
    expect(Validators.price('12,50'), isNull);
  });

  test('productName rechaza solo espacios', () {
    expect(Validators.productName('  '), 'Ingresa el nombre');
    expect(Validators.productName('Gomitas'), isNull);
  });
}
