enum RoadsideChatMessageType { text, photo, system, quickReply }

class RoadsideChatMessage {
  const RoadsideChatMessage({
    required this.text,
    required this.isMine,
    this.type = RoadsideChatMessageType.text,
    this.timestamp,
    this.photoUrl,
  });

  final String text;
  final bool isMine;
  final RoadsideChatMessageType type;
  final DateTime? timestamp;
  final String? photoUrl;
}
