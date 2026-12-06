import 'package:flutter_test/flutter_test.dart';
import 'package:pey_app/features/auth/data/dtos/user_response_dto.dart';

void main() {
  test('fromJson acepta id numérico', () {
    final dto = UserResponseDto.fromJson({
      'id': 7,
      'email': 'a@b.mx',
      'name': 'Ana',
      'createdAt': '2026-12-05T10:00:00',
    });
    expect(dto.toEntity().id, '7');
  });
}
