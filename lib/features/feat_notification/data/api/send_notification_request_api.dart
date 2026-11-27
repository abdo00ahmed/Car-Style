import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:http/http.dart' as http;
import 'package:motory_project/features/feat_notification/data/feature_notification_result/notification_result.dart';

@injectable
class SendNotificationRequestApi {
  static const String _baseUrl = 'https://firebase-admin-ntf.runasp.net/';
  static const String _sendNotificationEndpoint = '/send-notification';
  Future<NotificationResult> sendNotification({
    required String fcmToken,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final url = Uri.parse('$_baseUrl$_sendNotificationEndpoint');
      final requestBody = jsonEncode({
        'fcmToken': fcmToken,
        'title': title,
        'body': body,
        'data': data ?? {},
      });
      final response = await http
          .post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: requestBody,
          )
          .timeout(const Duration(seconds: 15));

      final responseBody = response.body.trim();

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return NotificationResult(success: true);
      }

      String errorMessage;
      try {
        final decoded = jsonDecode(responseBody);
        errorMessage = decoded is Map && decoded['error'] is String
            ? decoded['error'] as String
            : responseBody;
      } catch (_) {
        errorMessage = responseBody.isEmpty
            ? 'Notification server returned an empty response.'
            : responseBody;
      }

      return NotificationResult(success: false, errorMessage: errorMessage);
    } catch (e) {
      return NotificationResult(
        success: false,
        errorMessage: 'Failed to reach notification server: $e',
      );
    }
  }

  Future<String?> getFcmTokenFromFirebase(
    String? userId, {
    String? email,
  }) async {
    if (userId != null && userId.isNotEmpty) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (doc.exists) {
        final data = doc.data();
        return data?['fcmToken'] as String?;
      }
    }

    if (email != null && email.isNotEmpty) {
      final query = await FirebaseFirestore.instance
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        return query.docs.first.data()['fcmToken'] as String?;
      }
    }

    if (userId != null && userId.isNotEmpty) {
      final query = await FirebaseFirestore.instance
          .collection('users')
          .where('userName', isEqualTo: userId)
          .limit(1)
          .get();
      if (query.docs.isNotEmpty) {
        return query.docs.first.data()['fcmToken'] as String?;
      }
    }

    return null;
  }

  Future<void> sendToUsersByRole({
    required String role,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    final users = await FirebaseFirestore.instance
        .collection('users')
        .where('role', isEqualTo: role)
        .get();
    final tokens = users.docs
        .map((doc) => doc.data()['fcmToken'] as String?)
        .whereType<String>()
        .where((token) => token.isNotEmpty)
        .toSet();

    for (final token in tokens) {
      await sendNotification(
        fcmToken: token,
        title: title,
        body: body,
        data: data,
      );
    }
  }

  Future<void> sendToUser({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    if (userId.isEmpty) return;
    final token = await getFcmTokenFromFirebase(userId);
    if (token == null || token.isEmpty) return;

    await sendNotification(
      fcmToken: token,
      title: title,
      body: body,
      data: data,
    );
  }
}
