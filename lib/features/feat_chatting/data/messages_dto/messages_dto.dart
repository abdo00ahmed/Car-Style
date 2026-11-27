import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:motory_project/features/feat_chatting/domain/message_entity/message_entity.dart';

class MessagesDto {
  String? status;
  String? id;
  String? ticketId;

  String? senderId;
  String? senderFCMToken;
  String? text;
  DateTime? time;
  String? senderRole; // New field to store the sender's role
  String? receiverId;
  bool? isDeleted; // New field to indicate if the message is deleted
  String? senderName;
  MessagesDto({
    required this.id,
    required this.ticketId,
    required this.text,
    this.time,
    required this.senderId,
    this.senderFCMToken,
    required this.senderRole,
    required this.status,
    required this.receiverId,
    required this.isDeleted,
    required this.senderName,
  });
  Map<String, dynamic> toFireStore() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'text': text,
      'sent_at': FieldValue.serverTimestamp(),
      'sender_id': senderId,
      'sender_fcm_token': senderFCMToken,
      'sender_route': senderRole,
      'status': status,
      'receiver_id': receiverId,
      'is_deleted': isDeleted,
      'sender_name': senderName,
    };
  }

  MessagesDto.fromFirestore(Map<String, dynamic> json) {
    id = json['id'] ?? '';
    ticketId = json['ticket_id'] ?? '';
    senderName =
        json['sender_name'] ?? ''; // Retrieve senderName from Firestore
    text = json['text'] ?? '';

    final sentAt = json['sent_at'];
    if (sentAt is Timestamp) {
      time = sentAt.toDate();
    } else if (sentAt is String) {
      time = DateTime.tryParse(sentAt);
    } else if (sentAt is DateTime) {
      time = sentAt;
    } else {
      time = null;
    }

    senderId = json['sender_id'] ?? '';
    senderFCMToken = json['sender_fcm_token'] ?? '';
    senderRole =
        json['sender_route'] ?? ''; // Retrieve senderRole from Firestore
    status = json['status'] ?? ''; // Retrieve status from Firestore
    receiverId =
        json['receiver_id'] ?? ''; // Retrieve receiverId from Firestore
    isDeleted =
        json['is_deleted'] ?? false; // Retrieve isDeleted from Firestore
  }
  MessagesDto copywith({
    String? status,
    String? id,
    String? ticketId,
    String? senderName,
    String? senderId,
    String? senderFCMToken,
    String? text,
    DateTime? time,
    String? senderRole, // New field to store the sender's role
    String? receiverId,
    bool? isDeleted,
  }) {
    return MessagesDto(
      status: status ?? this.status,
      id: id ?? this.id,
      ticketId: ticketId ?? this.ticketId,
      senderName: senderName ?? this.senderName,
      text: text ?? this.text,
      time: time ?? this.time,
      senderId: senderId ?? this.senderId,
      senderFCMToken: senderFCMToken ?? this.senderFCMToken,
      senderRole:
          senderRole ?? this.senderRole, // Include senderRole in copyWith
      receiverId:
          receiverId ?? this.receiverId, // Include receiverId in copyWith
      isDeleted: isDeleted ?? this.isDeleted, // Include isDeleted in copyWith
    );
  }

  MessageEntity toEntity() {
    return MessageEntity(
      status: status ?? '',
      id: id ?? '',
      ticketId: ticketId ?? '',
      senderName: senderName ?? '',
      text: text ?? '',
      time: time ?? DateTime.now(),
      senderId: senderId ?? '',
      senderFCMToken: senderFCMToken ?? '',
      senderRole: senderRole ?? '',
      receiverId: receiverId ?? '',
      isDeleted: isDeleted ?? false,
    );
  }
}
