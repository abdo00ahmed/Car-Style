class CSTicketMessage {
  final String sender;
  final String text;
  final String time;

  CSTicketMessage({
    required this.sender,
    required this.text,
    required this.time,
  });
}

class CSTicket {
  final String id;
  final String customerName;
  final String issueTitle;
  final String priority;
  String status;
  final String timestamp;
  bool assigned;
  final String category;
  final String description;
  final List<CSTicketMessage> messages;
  String? agentName;

  CSTicket({
    required this.id,
    required this.customerName,
    required this.issueTitle,
    required this.priority,
    required this.status,
    required this.timestamp,
    required this.assigned,
    required this.category,
    required this.description,
    required this.messages,
    this.agentName,
  });
}

class CSTicketStore {
  static final List<CSTicket> allTickets = [
    CSTicket(
      id: 'CS-1001',
      customerName: 'Layla Al Mansoori',
      issueTitle: 'Payment was charged twice',
      priority: 'High',
      status: 'Open',
      timestamp: '10 min ago',
      assigned: false,
      category: 'Payment',
      description:
          'Customer reports duplicate payment after placing a service order. Need to review the invoice and confirm correct status.',
      messages: [
        CSTicketMessage(
          sender: 'customer',
          text:
              'I was charged twice for one booking and my app still says pending.',
          time: '09:14',
        ),
        CSTicketMessage(
          sender: 'agent',
          text:
              'I am checking the billing history now. Please confirm the order reference.',
          time: '09:18',
        ),
      ],
    ),
    CSTicket(
      id: 'CS-1002',
      customerName: 'Omar Rahman',
      issueTitle: 'Vehicle diagnostics not syncing',
      priority: 'Medium',
      status: 'Open',
      timestamp: '24 min ago',
      assigned: false,
      category: 'Technical',
      description:
          'Diagnostics report is showing a stall even though the latest scan was completed a few minutes ago.',
      messages: [
        CSTicketMessage(
          sender: 'customer',
          text:
              'The tech scan page says my car is unavailable even after the service was completed.',
          time: '08:50',
        ),
      ],
    ),
    CSTicket(
      id: 'CS-1003',
      customerName: 'Huda Al Jaber',
      issueTitle: 'Order delivery ETA mismatch',
      priority: 'Low',
      status: 'In Progress',
      timestamp: '1 hour ago',
      assigned: true,
      agentName: 'Customer Service Agent',
      category: 'Order Issue',
      description:
          'Customer says the estimated arrival time changed after checkout and needs a proper update.',
      messages: [
        CSTicketMessage(
          sender: 'customer',
          text:
              'I expected the order to arrive today but the last update says tomorrow.',
          time: '07:50',
        ),
        CSTicketMessage(
          sender: 'agent',
          text:
              'I can review the ETA with the operations team and confirm the updated schedule.',
          time: '08:05',
        ),
      ],
    ),
    CSTicket(
      id: 'CS-1004',
      customerName: 'Rami Haddad',
      issueTitle: 'Can not update subscription payment',
      priority: 'High',
      status: 'Resolved',
      timestamp: 'Today',
      assigned: true,
      agentName: 'Customer Service Agent',
      category: 'Payment',
      description:
          'The card update form is freezing after the last card details are entered.',
      messages: [
        CSTicketMessage(
          sender: 'customer',
          text:
              'The card entry page kept crashing, but it now works after a retry.',
          time: '06:40',
        ),
        CSTicketMessage(
          sender: 'agent',
          text:
              'We’ve confirmed the payment flow and marked the ticket resolved.',
          time: '06:55',
        ),
      ],
    ),
  ];

  static List<CSTicket> get queueTickets => allTickets
      .where((ticket) => !ticket.assigned && ticket.status != 'Resolved')
      .toList();

  static List<CSTicket> get escalatedTickets => allTickets
      .where((ticket) => ticket.status == 'Escalated')
      .toList();

  static List<CSTicket> get myTickets =>
      allTickets.where((ticket) => ticket.assigned).toList();

  static void assignToMe(String ticketId) {
    final ticket = allTickets.firstWhere((item) => item.id == ticketId);
    ticket.assigned = true;
    ticket.agentName = 'Customer Service Agent';
    ticket.status = 'In Progress';
  }

  static void assignTicketToAgent(String ticketId, String agentName) {
    final ticket = allTickets.firstWhere((item) => item.id == ticketId);
    ticket.assigned = true;
    ticket.agentName = agentName;
    ticket.status = 'In Progress';
  }

  static void escalateTicket(String ticketId) {
    final ticket = allTickets.firstWhere((item) => item.id == ticketId);
    ticket.status = 'Escalated';
  }

  static void resolveTicket(String ticketId) {
    final ticket = allTickets.firstWhere((item) => item.id == ticketId);
    ticket.status = 'Resolved';
    ticket.assigned = true;
  }

  static void addReply(String ticketId, String sender, String text) {
    final ticket = allTickets.firstWhere((item) => item.id == ticketId);
    ticket.messages.add(
      CSTicketMessage(
        sender: sender,
        text: text,
        time: DateTime.now().toLocal().toString().substring(11, 16),
      ),
    );
  }
}
