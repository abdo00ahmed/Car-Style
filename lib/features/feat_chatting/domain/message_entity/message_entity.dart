class MessageEntity {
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
  MessageEntity({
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
}
