import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';

class QueueTicketCard extends StatelessWidget {
  final TicketsEntity ticket;
  final List<String> agents;
  final ValueChanged<String> onAssign;
  final VoidCallback onOpenChat;

  const QueueTicketCard({
    super.key,
    required this.ticket,
    required this.agents,
    required this.onAssign,
    required this.onOpenChat,
  });

  @override
  Widget build(BuildContext context) {
    final isWaitingTooLong =
        ticket.priority == 'High' || ticket.status == 'Open';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ticket.customer,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              if (isWaitingTooLong)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppThemeDark.redColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Waiting too long',
                    style: TextStyle(color: Colors.white, fontSize: 11),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(ticket.title),
          const SizedBox(height: 8),
          Text(
            '${ticket.opendAt} • ${ticket.type}',
            style: TextStyle(color: Colors.grey[400]),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: agents.first,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: agents
                      .map(
                        (agent) => DropdownMenuItem(
                          value: agent,
                          child: Text(agent),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) onAssign(value);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: onOpenChat,
                  child: const Text('Open Chat'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
