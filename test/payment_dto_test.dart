import 'package:flutter_test/flutter_test.dart';
import 'package:motory_project/features/feat_payment/data/dto/payment_dto.dart';

void main() {
  group('PaymentDto checkout URL parsing', () {
    test('reads camel-case fields from the payment API response', () {
      final dto = PaymentDto.fromJson({
        'checkoutUrl': 'https://payments.example/checkout/session-1',
        'clientSecret': 'secret',
        'publicKey': 'public',
        'reused': true,
      });

      expect(dto.checkoutUrl, 'https://payments.example/checkout/session-1');
      expect(dto.clientSecret, 'secret');
      expect(dto.publicKey, 'public');
      expect(dto.reused, isTrue);
    });

    test('continues to read snake-case fields', () {
      final dto = PaymentDto.fromJson({
        'checkout_url': 'https://payments.example/checkout/session-2',
        'client_secret': 'secret',
        'public_key': 'public',
        'reused': false,
      });

      expect(dto.checkoutUrl, 'https://payments.example/checkout/session-2');
      expect(dto.clientSecret, 'secret');
      expect(dto.publicKey, 'public');
      expect(dto.reused, isFalse);
    });
  });
}
