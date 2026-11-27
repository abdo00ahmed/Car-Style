import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';

class EscalatedTicketCard extends StatelessWidget {
  final TicketsEntity ticket;
  final VoidCallback onResolve;
  final VoidCallback onReassign;

  const EscalatedTicketCard({
    super.key,
    required this.ticket,
    required this.onResolve,
    required this.onReassign,
  });

  @override
  Widget build(BuildContext context) {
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
                  'Escalated',
                  style: TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(ticket.title),
          const SizedBox(height: 6),
          Text(ticket.title, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onResolve,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppThemeDark.greenColor,
                  ),
                  child: const Text('Resolve'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: onReassign,
                  child: const Text('Reassign'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
