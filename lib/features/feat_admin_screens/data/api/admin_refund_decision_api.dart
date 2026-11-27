import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class AdminRefundDecisionApi {
  static const _baseUrl = 'https://firebase-admin-ntf.runasp.net/api';

  Future<void> acceptRefund({required String orderId}) async {
    await _post(Uri.parse('$_baseUrl/payments/refund'), orderId: orderId);
  }

  Future<void> declineRefund({required String orderId}) async {
    await _post(
      Uri(
        scheme: 'https',
        host: 'firebase-admin-ntf.runasp.net',
        pathSegments: ['api', 'orders', orderId, 'refund-decline'],
      ),
      orderId: orderId,
    );
  }

  Future<void> _post(Uri uri, {required String orderId}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('You must be signed in to decide a refund request.');
    }

    final idToken = await user.getIdToken(true);
    if (idToken == null || idToken.isEmpty) {
      throw Exception('Could not authenticate the refund decision.');
    }

    final response = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $idToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'orderId': orderId}),
    );
    if (response.statusCode == 200) return;

    final responseBody = response.body.trim();
    throw Exception(
      'Refund decision failed (HTTP ${response.statusCode}): '
      '${responseBody.isEmpty ? response.reasonPhrase ?? "Unknown error" : responseBody}',
    );
  }
}
