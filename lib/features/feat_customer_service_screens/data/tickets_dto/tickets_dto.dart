import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';
import 'package:motory_project/features/feat_chatting/data/messages_dto/messages_dto.dart';

class TicketsDto {
  String? agent;
  DateTime? opendAt;
  DateTime? closedAt;
  String? customer;
  String? desc;
  String? id;
  String? priority;
  String? status;
  String? type;
  String? title;
  List<MessagesDto>? messages = [];
  TicketsDto({
    required this.agent,
    required this.opendAt,
    required this.closedAt,
    required this.customer,
    required this.desc,
    this.id,
    required this.priority,
    required this.status,
    required this.type,
    required this.messages,
    required this.title,
  });
  TicketsDto.fromFirebase(Map<String, dynamic> json) {
    json['agent'] != null ? agent = json['agent'] : agent = '';
    json['opendAt'] != null
        ? opendAt = DateTime.parse(json['opendAt'])
        : opendAt = null;
    json['closedAt'] != null
        ? closedAt = DateTime.parse(json['closedAt'])
        : closedAt = null;
    json['customer'] != null ? customer = json['customer'] : customer = '';
    json['desc'] != null ? desc = json['desc'] : desc = '';
    json['id'] != null ? id = json['id'] : id = '';
    json['priority'] != null ? priority = json['priority'] : priority = '';
    status = TicketStatus.normalize(json['status'] as String?);
    json['type'] != null ? type = json['type'] : type = '';
    json['title'] != null ? title = json['title'] : title = '';
    if (json['messages'] != null) {
      messages = (json['messages'] as List)
          .map((messageJson) => MessagesDto.fromFirestore(messageJson))
          .toList();
    } else {
      messages = [];
    }
  }
  Map<String, dynamic> toFirebase() {
    return {
      'agent': agent,
      'opendAt': opendAt?.toIso8601String(),
      'closedAt': closedAt?.toIso8601String(),
      'customer': customer,
      'desc': desc,
      'id': id,
      'priority': priority,
      'status': TicketStatus.normalize(status),
      'type': type,
      'title': title,
    };
  }

  TicketsDto copyWith({
    String? agent,
    DateTime? opendAt,
    DateTime? closedAt,
    String? customer,
    String? desc,
    String? id,
    String? priority,
    String? status,
    String? type,
    List<MessagesDto>? messages,
    String? title,
  }) {
    return TicketsDto(
      agent: agent ?? this.agent,
      opendAt: opendAt ?? this.opendAt,
      closedAt: closedAt ?? this.closedAt,
      customer: customer ?? this.customer,
      desc: desc ?? this.desc,
      id: id ?? this.id,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      type: type ?? this.type,
      messages: messages ?? this.messages,
      title: title ?? this.title,
    );
  }

  TicketsEntity toEntity() {
    return TicketsEntity(
      desc: desc ?? '',
      agent: agent ?? '',
      closedAt: closedAt ?? DateTime.now(),
      customer: customer ?? '',
      title: title ?? '',
      type: type ?? '',
      id: id ?? '',
      opendAt: opendAt ?? DateTime.now(),
      priority: priority ?? '',
      status: TicketStatus.normalize(status),
      messages: [
        if (messages != null)
          ...messages!.map((messageDto) => messageDto.toEntity()).toList(),
      ],
    );
  }
}
