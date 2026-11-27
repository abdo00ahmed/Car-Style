import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import 'package:motory_project/features/feat_payment/data/dto/refund_dto.dart';
import 'package:motory_project/features/feat_payment/network/payment_network.dart';

@injectable
class CheckStatusApi {
  Future<PaymentNetworkResult<RefundDto>> checkPaymentStatus({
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
    final idToken = await user.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      return PaymentError<RefundDto>(
        'Could not authenticate payment status request.',
      );
    }

    final baseUrl = 'https://firebase-admin-ntf.runasp.net/';
    final endpoint = 'api/payments/status/';
    final uri = Uri.parse(
      '$baseUrl$endpoint${Uri.encodeComponent(normalizedOrderId)}',
    );
    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $idToken',
        'Content-Type': 'application/json',
      },
    );
    switch (response.statusCode) {
      case 200:
        final body = response.body;

        final jsonBody = jsonDecode(body);
        if (jsonBody is! Map<String, dynamic>) {
          throw Exception(
            'The check status API returned an invalid response body.',
          );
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
