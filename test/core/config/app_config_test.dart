import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/core/config/app_config.dart';

void main() {
  test('pollInterval es 10 s', () {
    expect(AppConfig.pollInterval, const Duration(seconds: 10));
  });

  test('apiUrl por defecto termina en /api', () {
    expect(AppConfig.apiUrl.endsWith('/api'), isTrue);
  });
}
