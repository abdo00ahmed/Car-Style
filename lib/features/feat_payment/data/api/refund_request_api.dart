import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_payment/data/dto/refund_request_dto.dart';
import 'package:motory_project/features/feat_payment/network/payment_network.dart';

@injectable
class RefundRequestApi {
  Future<PaymentNetworkResult<RefundRequestDto>> refundRequest({
    required String orderId,
  }) async {
    final normalizedOrderId = orderId.trim();
    if (normalizedOrderId.isEmpty) {
      return PaymentError<RefundRequestDto>('Missing order ID.');
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return PaymentError<RefundRequestDto>(
        'You must be signed in to request a refund.',
      );
    }

    try {
      final idToken = await user.getIdToken(true);
      if (idToken == null || idToken.isEmpty) {
        return PaymentError<RefundRequestDto>(
          'Could not authenticate refund request.',
        );
      }

      final uri = Uri(
        scheme: 'https',
        host: 'firebase-admin-ntf.runasp.net',
        pathSegments: ['api', 'orders', normalizedOrderId, 'refund-request'],
      );
      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $idToken',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 202) {
        if (response.body.isEmpty) {
          return PaymentError<RefundRequestDto>(
            'The refund request API returned an empty response.',
          );
        }
        final jsonBody = jsonDecode(response.body);
        if (jsonBody is! Map<String, dynamic>) {
          return PaymentError<RefundRequestDto>(
            'The refund request API returned an invalid response.',
          );
        }
        return PaymentSuccess(RefundRequestDto.fromJson(jsonBody));
      }

      final responseDetails = response.body.trim();
      return PaymentError<RefundRequestDto>(
        'HTTP ${response.statusCode}: '
        '${responseDetails.isNotEmpty ? responseDetails : response.reasonPhrase ?? "Unknown error"}',
      );
    } catch (error) {
      return PaymentError<RefundRequestDto>('Refund request failed: $error');
    }
  }
}
