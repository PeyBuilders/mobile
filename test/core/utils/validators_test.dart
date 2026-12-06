import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/core/utils/validators.dart';

void main() {
  test('stock valida vacío, texto, rango y acepta valores dentro de la capacidad', () {
    expect(Validators.stock('', 10), 'Ingresa la cantidad');
    expect(Validators.stock('abc', 10), 'Solo números enteros');
    expect(Validators.stock('2.5', 10), 'Solo números enteros');
    expect(Validators.stock('-1', 10), 'Entre 0 y 10');
    expect(Validators.stock('11', 10), 'Entre 0 y 10');
    expect(Validators.stock('10', 10), isNull);
    expect(Validators.stock(' 0 ', 10), isNull);
  });

  test('price rechaza cero y tres decimales; acepta coma decimal', () {
    expect(Validators.price(''), 'Ingresa el precio');
    expect(Validators.price('0'), 'El precio debe ser mayor a 0');
    expect(Validators.price('abc'), 'Precio inválido');
    expect(Validators.price('12.555'), 'Máximo dos decimales');
    expect(Validators.price('12,50'), isNull);
    expect(Validators.parsePrice('12,50'), 12.5);
    expect(Validators.parsePrice(' 15 '), 15.0);
  });

  test('productName rechaza solo espacios', () {
    expect(Validators.productName('  '), 'Ingresa el nombre');
    expect(Validators.productName('Gomitas'), isNull);
  });
}
