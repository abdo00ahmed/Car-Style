import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit_states.dart';
import 'package:motory_project/features/feat_chatting/presentation/view/cs_chat_room_screen.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';
import 'package:motory_project/features/feat_customer_service_screens/data/tickets_dto/tickets_dto.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CSMYTicketsScreen extends StatefulWidget {
  const CSMYTicketsScreen({super.key});

  @override
  State<CSMYTicketsScreen> createState() => _CSMYTicketsScreenState();
}

class _CSMYTicketsScreenState extends State<CSMYTicketsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<TicketsCubit>().intend(event: GetTicketsByAgentIntent());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppThemeDark.primaryColor,
        title: const Text('My Tickets'),
      ),
      body: BlocBuilder<TicketsCubit, TicketsState>(
        builder: (context, state) {
          final tickets = state is GetTicketsByAgentSuccessState
              ? state.tickets
              : <TicketsEntity>[];
          if (state is TicketsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return tickets.isEmpty
              ? const Center(child: Text('No tickets assigned to you'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tickets.length,
                  itemBuilder: (context, index) {
                    final ticket = tickets[index];
                    final status = TicketStatus.normalize(ticket.status);
                    final canOpenChat = status == TicketStatus.opened;
                    return GestureDetector(
                      onTap: canOpenChat
                          ? () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      CSChatRoomScreen(ticket: ticket),
                                ),
                              );
                            }
                          : null,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppThemeDark.itemColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppThemeDark.textColor.withOpacity(0.06),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    ticket.customer,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _statusColor(
                                      status,
                                    ).withOpacity(0.16),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    status,
                                    style: TextStyle(
                                      color: _statusColor(status),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              ticket.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              ticket.desc,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppThemeDark.textColor.withOpacity(0.72),
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    _formatDate(ticket.opendAt),
                                    style: TextStyle(
                                      color: AppThemeDark.textColor.withOpacity(
                                        0.5,
                                      ),
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                if (status == TicketStatus.waitingForAgent)
                                  _actionButton(
                                    label: 'Open ticket',
                                    icon: Icons.play_arrow_rounded,
                                    onPressed: () => _updateStatus(
                                      ticket,
                                      TicketStatus.opened,
                                    ),
                                  ),
                                if (status == TicketStatus.opened) ...[
                                  _actionButton(
                                    label: 'Close ticket',
                                    icon: Icons.check_rounded,
                                    onPressed: () => _updateStatus(
                                      ticket,
                                      TicketStatus.closed,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: AppThemeDark.pink,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
        },
      ),
    );
  }

  Future<void> _updateStatus(TicketsEntity ticket, String status) async {
    final cubit = context.read<TicketsCubit>();
    await cubit.intend(
      event: UpdateTicketStatusIntent(),
      dto: TicketsDto(
        agent: ticket.agent,
        opendAt: ticket.opendAt,
        closedAt: ticket.closedAt,
        customer: ticket.customer,
        desc: ticket.desc,
        id: ticket.id,
        priority: ticket.priority,
        status: ticket.status,
        type: ticket.type,
        title: ticket.title,
        messages: [],
      ),
      newStatus: status,
    );
    if (mounted) await cubit.refresh();
  }

  Widget _actionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        backgroundColor: AppThemeDark.primaryColor,
        foregroundColor: AppThemeDark.pink,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (TicketStatus.normalize(status)) {
      case TicketStatus.opened:
        return AppThemeDark.pink;
      case TicketStatus.closed:
        return AppThemeDark.greenColor;
      default:
        return AppThemeDark.focusAndButtonColor;
    }
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.day.toString().padLeft(2, '0')}/${local.month.toString().padLeft(2, '0')}/${local.year}';
  }
}
