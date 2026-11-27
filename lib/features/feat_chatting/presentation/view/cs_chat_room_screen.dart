import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_chatting/data/messages_dto/messages_dto.dart';
import 'package:motory_project/features/feat_chatting/domain/message_entity/message_entity.dart';
import 'package:motory_project/features/feat_chatting/presentation/model_view/chatting_cubit.dart';
import 'package:motory_project/features/feat_chatting/presentation/model_view/chatting_cubit_states.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';
import 'package:motory_project/features/feat_customer_service_screens/data/tickets_dto/tickets_dto.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit.dart';

class CSChatRoomScreen extends StatefulWidget {
  final TicketsEntity ticket;

  const CSChatRoomScreen({super.key, required this.ticket});

  @override
  State<CSChatRoomScreen> createState() => _CSChatRoomScreenState();
}

class _CSChatRoomScreenState extends State<CSChatRoomScreen> {
  final _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    context.read<ChattingCubit>().loadMessages(widget.ticket.id);
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position.maxScrollExtent;
    if (position <= 0) return;

    _scrollController.animateTo(
      position,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ticket = widget.ticket;
    List<MessageEntity> messagess = [];

    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      appBar: AppBar(title: Text(ticket.title)),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppThemeDark.itemColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${ticket.customer} • ${ticket.type}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(ticket.title),
              ],
            ),
          ),
          Expanded(
            child: BlocBuilder<ChattingCubit, ChattingState>(
              builder: (BuildContext context, ChattingState state) {
                if (state is ChattingLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is ChattingCubitError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }
                if (state is ChattingLoaded) {
                  messagess = List.of(state.messages)
                    ..sort((a, b) {
                      final aTime =
                          a.time ?? DateTime.fromMillisecondsSinceEpoch(0);
                      final bTime =
                          b.time ?? DateTime.fromMillisecondsSinceEpoch(0);
                      return aTime.compareTo(bTime);
                    });
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _scrollToBottom();
                  });
                  return ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: messagess.length,
                    itemBuilder: (context, index) {
                      final message = messagess[index];
                      final isAgent = message.senderRole == 'agent';
                      return Align(
                        alignment: isAgent
                            ? Alignment.bottomRight
                            : Alignment.bottomLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.72,
                          ),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isAgent
                                ? AppThemeDark.pink
                                : AppThemeDark.itemColor,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message.text ?? '',
                                style: TextStyle(
                                  color: isAgent
                                      ? Colors.white
                                      : AppThemeDark.textColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatTime(message.time),
                                style: TextStyle(
                                  color: isAgent
                                      ? Colors.white70
                                      : Colors.grey[400],
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    style: TextStyle(color: AppThemeDark.textColor),
                    decoration: InputDecoration(
                      hintText: 'Type a message',
                      hintStyle: TextStyle(
                        color: AppThemeDark.textColor.withValues(alpha: 0.6),
                      ),
                      fillColor: AppThemeDark.itemColor,
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    final text = _messageController.text.trim();
                    if (text.isEmpty) return;
                    context.read<ChattingCubit>().sendMessage(
                      MessagesDto(
                        id: '',
                        ticketId: ticket.id,
                        text: text,
                        senderId: FirebaseAuth.instance.currentUser?.uid ?? '',
                        senderRole: 'agent',
                        status: 'sent',
                        receiverId: ticket.customer,
                        isDeleted: false,
                        senderName: ticket.agent,
                      ),
                    );
                    _messageController.clear();
                  },
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
          if (TicketStatus.normalize(ticket.status) == TicketStatus.opened)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _closeTicket(ticket),
                  icon: const Icon(Icons.check),
                  label: const Text('Close Ticket'),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (_) => Container(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Solution Options',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 12),
                              _solutionTile(
                                'Refund processed and payment updated',
                              ),
                              _solutionTile('Send a fresh diagnostic report'),
                              _solutionTile(
                                'Reschedule the delivery and notify the customer',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.lightbulb_outline),
                    label: const Text('Solution Options'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text('Escalate to Admin'),
                          content: const Text(
                            'This ticket will be escalated and marked for admin review.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () async {
                                final navigator = Navigator.of(context);
                                Navigator.pop(context);
                                await _updateTicketStatus(
                                  ticket,
                                  TicketStatus.escalated,
                                );
                                if (!mounted) return;
                                navigator.pop();
                              },
                              child: const Text('Confirm'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.warning_amber_rounded),
                    label: const Text('Escalate'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppThemeDark.redColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _solutionTile(String text) {
    return ListTile(
      title: Text(text),
      onTap: () {
        setState(() {
          context.read<ChattingCubit>().sendMessage(
            MessagesDto(
              id: '',
              ticketId: widget.ticket.id,
              text: text,
              time: DateTime.now(),
              senderId: FirebaseAuth.instance.currentUser?.uid ?? '',
              senderRole: 'agent',
              status: 'sent',
              receiverId: widget.ticket.customer,
              isDeleted: false,
              senderName: widget.ticket.agent,
            ),
          );
        });
        Navigator.pop(context);
      },
    );
  }

  Future<void> _closeTicket(TicketsEntity ticket) async {
    await _updateTicketStatus(ticket, TicketStatus.closed);
  }

  Future<void> _updateTicketStatus(
    TicketsEntity ticket,
    String status,
  ) async {
    await context.read<TicketsCubit>().intend(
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
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final local = time.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}
