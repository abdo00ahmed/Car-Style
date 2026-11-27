import 'package:motory_project/features/feat_chatting/domain/message_entity/message_entity.dart';

abstract final class TicketStatus {
  static const waitingForAgent = 'waiting_for_agent';
  static const opened = 'opened';
  static const closed = 'closed';
  static const escalated = 'escalated';

  static String normalize(String? value) {
    switch (value?.toLowerCase()) {
      case opened:
      case 'open':
        return opened;
      case closed:
      case 'resolved':
        return closed;
      case escalated:
        return escalated;
      case waitingForAgent:
      case 'waiting for agent':
      default:
        return waitingForAgent;
    }
  }
}

class TicketsEntity {
  String agent;
  DateTime opendAt;
  DateTime closedAt;
  String customer;
  String title;
  String id;
  String priority;
  String status;
  String type;
  String desc;
  List<MessageEntity> messages = [];
  TicketsEntity({
    required this.agent,
    required this.opendAt,
    required this.closedAt,
    required this.customer,
    required this.title,
    required this.id,
    required this.priority,
    required this.status,
    required this.type,
    required this.messages,
    required this.desc,
  });
}
