import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import 'package:motory_project/features/feat_payment/data/dto/refund_dto.dart';
import 'package:motory_project/features/feat_payment/network/payment_network.dart';

@injectable
class RefundApi {
  Future<PaymentNetworkResult<RefundDto>> refundPayment({
    String? orderId,
  }) async {
    final normalizedOrderId = orderId?.trim();
    if (normalizedOrderId == null || normalizedOrderId.isEmpty) {
      return PaymentError<RefundDto>('Missing order ID.');
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return PaymentError<RefundDto>(
        'You must be signed in to check payment status.',
      );
    }
    final uri = Uri.parse(
      'https://firebase-admin-ntf.runasp.net/api/payments/refund',
    );
    final idToken = await user.getIdToken(true);
    final response = await http.post(
      uri,
      body: {'orderId': normalizedOrderId},
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $idToken',
      },
    );
    switch (response.statusCode) {
      case 200:
        final body = response.body;
        if (body.isEmpty) {
          throw Exception('The refund API returned an empty response body.');
        }
        final jsonBody = jsonDecode(body);
        if (jsonBody is! Map<String, dynamic>) {
          throw Exception('The refund API returned an invalid response body.');
        }
        final refundDTO = RefundDto.fromJson(jsonBody);
        return PaymentSuccess(refundDTO);
      default:
        final responseDetails = response.body.trim();
        return PaymentError<RefundDto>(
          'HTTP ${response.statusCode}: '
          '${responseDetails.isNotEmpty ? responseDetails : response.reasonPhrase ?? "Unknown error"}',
        );
    }
  }
}
