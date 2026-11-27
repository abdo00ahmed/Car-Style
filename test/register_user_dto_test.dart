import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motory_project/features/feat_chatting/data/messages_dto/messages_dto.dart';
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

  group('MessagesDto', () {
    test('reads Firestore Timestamp sent_at values', () {
      final original = DateTime.utc(2026, 8, 28, 12, 30, 45);
      final dto = MessagesDto.fromFirestore({
        'id': 'msg-1',
        'ticket_id': 'ticket-1',
        'text': 'hello',
        'sent_at': Timestamp.fromDate(original),
        'sender_id': 'user-1',
        'sender_route': 'agent',
        'status': 'sent',
        'receiver_id': 'user-2',
        'is_deleted': false,
        'sender_name': 'Agent',
      });

      expect(dto.time, isNotNull);
      expect(dto.time!.toUtc(), original);
    });

    test('reads legacy ISO string sent_at values', () {
      final original = DateTime.utc(2026, 8, 28, 12, 30, 45);
      final dto = MessagesDto.fromFirestore({
        'id': 'msg-2',
        'ticket_id': 'ticket-1',
        'text': 'hello',
        'sent_at': original.toIso8601String(),
        'sender_id': 'user-1',
        'sender_route': 'agent',
        'status': 'sent',
        'receiver_id': 'user-2',
        'is_deleted': false,
        'sender_name': 'Agent',
      });

      expect(dto.time, isNotNull);
      expect(dto.time!.toUtc(), original);
    });
  });
}
