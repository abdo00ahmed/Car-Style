import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_payment/data/dto/payment_dto.dart';
import 'package:http/http.dart' as http;
import 'package:motory_project/features/feat_payment/network/payment_network.dart';

@injectable
class CreatePaymentApi {
  Future<PaymentNetworkResult<PaymentDto>> createPayment({
    String? orderId,
  }) async {
    final uri = Uri.parse(
      'https://firebase-admin-ntf.runasp.net/api/payments/create',
    );
    final user = FirebaseAuth.instance.currentUser;
    final idToken = await user!.getIdToken(true);
    final response = await http.post(
      uri,
      body: json.encode({'orderId': orderId}),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $idToken',
      },
    );
    switch (response.statusCode) {
      case 200:
        final body = json.decode(response.body);
        if (body is! Map<String, dynamic>) {
          throw Exception('The payment API returned an invalid response body.');
        }
        final paymentDTO = PaymentDto.fromJson(body);
        return PaymentSuccess(paymentDTO);
      default:
        final responseDetails = response.body.trim();
        return PaymentError<PaymentDto>(
          'HTTP ${response.statusCode}: '
          '${responseDetails.isNotEmpty ? responseDetails : response.reasonPhrase ?? "Unknown error"}',
        );
    }
  }
}
