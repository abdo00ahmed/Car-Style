import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit_states.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/create_ticket_screen.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/customer_chat_room_screen.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CustomerSupportScreen extends StatefulWidget {
  const CustomerSupportScreen({super.key});

  @override
  State<CustomerSupportScreen> createState() => _CustomerSupportScreenState();
}

class _CustomerSupportScreenState extends State<CustomerSupportScreen> {
  @override
  void initState() {
    super.initState();
    context.read<TicketsCubit>().intend(event: GetTicketsByCustomerIntent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppThemeDark.primaryColor,
        title: const Text('Support'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ticketsCubit = context.read<TicketsCubit>();
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateTicketScreen()),
          );
          if (mounted) {
            await ticketsCubit.intend(event: GetTicketsByCustomerIntent());
          }
        },
        backgroundColor: AppThemeDark.pink,
        child: const Icon(Icons.add),
      ),
      body: BlocBuilder<TicketsCubit, TicketsState>(
        builder: (BuildContext context, TicketsState state) {
          if (state is TicketsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TicketsError) {
            return Center(child: Text(state.message));
          } else if (state is GetTicketsByCustomerSuccessState) {
            final tickets = state.tickets;
            if (tickets.isEmpty) {
              return Center(
                child: Text(
                  'No tickets yet. Create a ticket to contact support.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppThemeDark.textColor, fontSize: 16),
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tickets.length,
              itemBuilder: (context, index) {
                final ticket = tickets[index];
                final canOpenChat =
                    TicketStatus.normalize(ticket.status) ==
                    TicketStatus.opened;
                return GestureDetector(
                  onTap: canOpenChat
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  CustomerChatRoomScreen(ticket: ticket),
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
                                ticket.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _statusColor(
                                  ticket.status,
                                ).withOpacity(0.16),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                TicketStatus.normalize(ticket.status),
                                style: TextStyle(
                                  color: _statusColor(ticket.status),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          ticket.desc,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppThemeDark.textColor.withOpacity(0.82),
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          ticket.type,
                          style: TextStyle(
                            color: AppThemeDark.textColor.withOpacity(0.5),
                            fontSize: 12,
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
                            if (canOpenChat)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Open chat',
                                    style: TextStyle(
                                      color: AppThemeDark.pink,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    color: AppThemeDark.pink,
                                    size: 19,
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else {
            return const Center(child: Text('No tickets available.'));
          }
        },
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
