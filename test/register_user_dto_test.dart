import 'package:flutter_test/flutter_test.dart';
import 'package:motory_project/features/register_feature/data/DTO/register_dto.dart';

void main() {
  group('RegisterUserDTO', () {
    test('preserves fcmToken through copyWith and toJson', () {
      final dto = RegisterUserDTO(
        email: 'user@example.com',
        id: '123',
        userName: 'user',
        phone: '01000000000',
        password: 'secret',
        role: 'customer',
      ).copyWith(fcmToken: 'token-123');

      expect(dto.fcmToken, 'token-123');
      expect(dto.toJson()['fcmToken'], 'token-123');
    });
  });
}
