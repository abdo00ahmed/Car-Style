import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_chatting/data/messages_dto/messages_dto.dart';
import 'package:motory_project/features/feat_chatting/domain/message_entity/message_entity.dart';
import 'package:motory_project/features/feat_chatting/presentation/model_view/chatting_cubit.dart';
import 'package:motory_project/features/feat_chatting/presentation/model_view/chatting_cubit_states.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';

class CustomerChatRoomScreen extends StatefulWidget {
  final TicketsEntity ticket;

  const CustomerChatRoomScreen({super.key, required this.ticket});

  @override
  State<CustomerChatRoomScreen> createState() => _CustomerChatRoomScreenState();
}

class _CustomerChatRoomScreenState extends State<CustomerChatRoomScreen> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (TicketStatus.normalize(widget.ticket.status) != TicketStatus.opened) {
      return;
    }
    context.read<ChattingCubit>().loadMessages(widget.ticket.id);
  }

  @override
  Widget build(BuildContext context) {
    if (TicketStatus.normalize(widget.ticket.status) != TicketStatus.opened) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.ticket.title)),
        body: const Center(
          child: Text('Chat is available when the ticket is opened.'),
        ),
      );
    }
    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      appBar: AppBar(title: Text(widget.ticket.title)),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppThemeDark.itemColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(widget.ticket.title),
          ),
          Expanded(
            child: BlocBuilder<ChattingCubit, ChattingState>(
              builder: (context, state) {
                final messages = switch (state) {
                  ChattingLoaded(:final messages) => messages,
                  ChattingSending(:final messages) => messages,
                  ChattingCubitError(:final messages) => messages,
                  _ => const <MessageEntity>[],
                };
                final sortedMessages = List<MessageEntity>.of(messages)
                  ..sort(
                    (a, b) => (a.time ?? DateTime(0)).compareTo(
                      b.time ?? DateTime(0),
                    ),
                  );
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: sortedMessages.length,
                  itemBuilder: (context, index) {
                    final message = sortedMessages[index];
                    final isCustomer = message.senderRole == 'customer';
                    return Align(
                      alignment: isCustomer
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.72,
                        ),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isCustomer
                              ? AppThemeDark.itemColor
                              : AppThemeDark.pink,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              message.text ?? '',
                              style: TextStyle(
                                color: isCustomer
                                    ? AppThemeDark.textColor
                                    : Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatTime(message.time),
                              style: TextStyle(
                                color: isCustomer
                                    ? Colors.grey[400]
                                    : Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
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
                      hintText: 'Reply to support',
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
                        ticketId: widget.ticket.id,
                        text: text,
                        senderId: FirebaseAuth.instance.currentUser?.uid ?? '',
                        senderRole: 'customer',
                        status: 'sent',
                        receiverId: widget.ticket.agent,
                        isDeleted: false,
                        senderName: widget.ticket.customer,
                      ),
                    );
                    _messageController.clear();
                  },
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final local = time.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}
