import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';
import 'package:motory_project/features/feat_chatting/presentation/view/cs_chat_room_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/features/feat_customer_service_screens/data/tickets_dto/tickets_dto.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit_states.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/admin_customer_service/escalated_ticket_card.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/admin_customer_service/queue_ticket_card.dart';

class AdminCustomerServiceManagementScreen extends StatefulWidget {
  const AdminCustomerServiceManagementScreen({super.key});

  @override
  State<AdminCustomerServiceManagementScreen> createState() =>
      _AdminCustomerServiceManagementScreenState();
}

class _AdminCustomerServiceManagementScreenState
    extends State<AdminCustomerServiceManagementScreen> {
  final List<String> _agents = ['Noura Al Ali', 'Sara Hasan', 'Khalid Fahad'];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<TicketsCubit>().intend(event: GetAllTicketsIntent());
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<TicketsCubit>().state;
    final allTickets = state is GetAllTicketsSuccessState
        ? state.tickets
        : <TicketsEntity>[];
    final queueTickets = allTickets
        .where((ticket) => ticket.agent.isEmpty && ticket.status != 'Resolved')
        .toList();
    final escalatedTickets = allTickets
        .where((ticket) => ticket.status == 'Escalated')
        .toList();

    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      appBar: AppBar(
        title: const Text('Customer Service Management'),
        backgroundColor: AppThemeDark.primaryColor,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(context.paddingMedium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Waiting Queue'),
            SizedBox(height: context.paddingSmall),
            if (queueTickets.isEmpty)
              _emptyState('No tickets waiting in the queue.')
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: queueTickets.length,
                itemBuilder: (context, index) {
                  final ticket = queueTickets[index];
                  return QueueTicketCard(
                    ticket: ticket,
                    agents: _agents,
                    onAssign: (agent) {
                      context.read<TicketsCubit>().intend(
                        event: UpdateTicketAgentIntent(),
                        dto: _dto(ticket),
                        newAgent: agent,
                      );
                      setState(() {});
                    },
                    onOpenChat: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CSChatRoomScreen(ticket: ticket),
                        ),
                      );
                    },
                  );
                },
              ),
            SizedBox(height: context.paddingLarge),
            _sectionTitle('Escalated Tickets'),
            SizedBox(height: context.paddingSmall),
            if (escalatedTickets.isEmpty)
              _emptyState('No tickets have been escalated yet.')
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: escalatedTickets.length,
                itemBuilder: (context, index) {
                  final ticket = escalatedTickets[index];
                  return EscalatedTicketCard(
                    ticket: ticket,
                    onResolve: () {
                      context.read<TicketsCubit>().intend(
                        event: UpdateTicketStatusIntent(),
                        dto: _dto(ticket),
                        newStatus: 'Resolved',
                      );
                    },
                    onReassign: () {
                      context.read<TicketsCubit>().intend(
                        event: UpdateTicketAgentIntent(),
                        dto: _dto(ticket),
                        newAgent: 'Admin Escalation Owner',
                      );
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: AppThemeDark.textColor,
        fontSize: context.fontMedium,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _emptyState(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: AppThemeDark.textColor,
          fontSize: context.fontSmall,
        ),
      ),
    );
  }

  TicketsDto _dto(TicketsEntity ticket) {
    return TicketsDto(
      agent: ticket.agent,
      opendAt: ticket.opendAt,
      closedAt: ticket.closedAt,
      customer: ticket.customer,
      desc: ticket.title,
      id: ticket.id,
      priority: ticket.priority,
      status: ticket.status,
      type: ticket.type,
      title: ticket.title,
      messages: [],
    );
  }
}
