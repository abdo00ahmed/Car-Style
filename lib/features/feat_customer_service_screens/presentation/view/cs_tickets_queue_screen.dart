import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_chatting/presentation/view/cs_chat_room_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/features/feat_customer_service_screens/data/tickets_dto/tickets_dto.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit_states.dart';

class CSTicketsQueueScreen extends StatefulWidget {
  const CSTicketsQueueScreen({super.key});

  @override
  State<CSTicketsQueueScreen> createState() => _CSTicketsQueueScreenState();
}

class _CSTicketsQueueScreenState extends State<CSTicketsQueueScreen> {
  @override
  void initState() {
    super.initState();
    final ticketsCubit = context.read<TicketsCubit>();
    Future.microtask(() {
      ticketsCubit.intend(event: GetAllTicketsIntent());
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppThemeDark.primaryColor,
        title: const Text('Tickets Queue'),
      ),
      body: BlocConsumer<TicketsCubit, TicketsState>(
        listener: (BuildContext context, TicketsState state) {
          if (state is TicketsError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
          if (state is UpdateTicketAgentSuccessState) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Ticket assigned successfully')),
            );
          }
        },
        builder: (BuildContext context, TicketsState state) {
          if (state is TicketsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is TicketsError) {
            return Center(child: Text(state.message));
          } else if (state is GetAllTicketsSuccessState) {
            final tickets = state.tickets;
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: tickets.length,
              itemBuilder: (context, index) {
                final ticket = tickets[index];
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
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: ticket.priority == 'High'
                                  ? AppThemeDark.redColor
                                  : ticket.priority == 'Medium'
                                  ? AppThemeDark.focusAndButtonColor
                                  : AppThemeDark.greenColor,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              ticket.priority,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(ticket.title, style: const TextStyle(fontSize: 16)),
                      const SizedBox(height: 6),
                      Text(
                        ticket.opendAt.toString(),
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppThemeDark.pink,
                              ),
                              onPressed: () async {
                                final ticketsCubit = context
                                    .read<TicketsCubit>();
                                await ticketsCubit.intend(
                                  event: UpdateTicketAgentIntent(),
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
                                  newAgent:
                                      FirebaseAuth.instance.currentUser?.uid,
                                );
                                await ticketsCubit.refresh();
                              },
                              child: const Text('Assign to Me'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        CSChatRoomScreen(ticket: ticket),
                                  ),
                                );
                              },
                              child: const Text('Open Chat'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          }
          return const Center(child: Text('No tickets available.'));
        },
      ),
    );
  }
}
