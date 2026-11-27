import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_chatting/data/messages_dto/messages_dto.dart';
import 'package:motory_project/features/feat_chatting/domain/message_entity/message_entity.dart';
import 'package:motory_project/features/feat_chatting/domain/use_cases/delete_message_use_case.dart';
import 'package:motory_project/features/feat_chatting/domain/use_cases/get_messages_by_ticket_id_use_case.dart';
import 'package:motory_project/features/feat_chatting/domain/use_cases/send_message_use_case.dart';
import 'package:motory_project/features/feat_chatting/domain/use_cases/update_message_status_use_case.dart';
import 'package:motory_project/features/feat_chatting/network/chatting_network.dart'
    as network;
import 'package:motory_project/features/feat_chatting/presentation/model_view/chatting_cubit_states.dart';
import 'package:motory_project/features/feat_notification/data/api/send_notification_request_api.dart';

@injectable
class ChattingCubit extends Cubit<ChattingState> {
  final GetMessagesByTicketIdUseCase _getMessages;
  final SendMessageUseCase _sendMessage;
  final DeleteMessageUseCase _deleteMessage;
  final UpdateMessageStatusUseCase _updateMessageStatus;
  final SendNotificationRequestApi _sendNotificationRequestApi;
  StreamSubscription<network.ChattingNetworkResult<List<MessageEntity>>>?
  _messagesSubscription;
  List<MessageEntity> messages = [];
  String? ticketId;

  ChattingCubit(
    this._getMessages,
    this._sendMessage,
    this._deleteMessage,
    this._updateMessageStatus,
    this._sendNotificationRequestApi,
  ) : super(ChattingInitial());

  void loadMessages(String id) {
    if (ticketId == id && _messagesSubscription != null) return;
    ticketId = id;
    _messagesSubscription?.cancel();
    emit(ChattingLoading());
    _messagesSubscription = _getMessages.execute(id).listen(_handleMessages);
  }

  Future<void> sendMessage(MessagesDto message) async {
    final id = ticketId;
    if (id == null || message.text?.trim().isEmpty != false) return;
    emit(ChattingSending(List.unmodifiable(messages)));
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      final messageWithSender = message.copywith(
        senderId: currentUser?.uid ?? '',
      );
      final result = await _sendMessage.execute(id, messageWithSender);
      if (result is network.ChattingSuccess<bool>) {
        await _notifyRecipient(messageWithSender);
      }
      if (result is network.ChattingError<bool>) {
        emit(
          ChattingCubitError(
            result.message,
            messages: List.unmodifiable(messages),
          ),
        );
      }
    } catch (error) {
      emit(
        ChattingCubitError(
          error.toString(),
          messages: List.unmodifiable(messages),
        ),
      );
    }
  }

  Future<void> _notifyRecipient(MessagesDto message) async {
    final receiverId = message.receiverId;
    if (receiverId == null || receiverId.isEmpty) return;

    try {
      final senderLabel = message.senderRole == 'agent' ? 'Agent' : 'Client';
      final recipientToken = await _sendNotificationRequestApi
          .getFcmTokenFromFirebase(receiverId);
      if (recipientToken == null || recipientToken.isEmpty) return;

      final result = await _sendNotificationRequestApi.sendNotification(
        fcmToken: recipientToken,
        title: 'New message from $senderLabel',
        body: message.text ?? 'You received a new message.',
        data: {'ticketId': message.ticketId ?? '', 'type': 'new_message'},
      );
      if (!result.success) {
        emit(
          ChattingCubitError(
            result.errorMessage ?? 'Message notification failed.',
            messages: List.unmodifiable(messages),
          ),
        );
      }
    } catch (error) {
      emit(
        ChattingCubitError(
          'Message sent, but notification failed: $error',
          messages: List.unmodifiable(messages),
        ),
      );
    }
  }

  Future<void> deleteMessage(MessagesDto message) async {
    try {
      final result = await _deleteMessage.execute(message);
      if (result is network.ChattingError<bool>) {
        emit(
          ChattingCubitError(
            result.message,
            messages: List.unmodifiable(messages),
          ),
        );
      }
    } catch (error) {
      emit(
        ChattingCubitError(
          error.toString(),
          messages: List.unmodifiable(messages),
        ),
      );
    }
  }

  Future<void> updateMessageStatus(MessagesDto message, String status) async {
    try {
      final result = await _updateMessageStatus.execute(message, status);
      if (result is network.ChattingError<bool>) {
        emit(
          ChattingCubitError(
            result.message,
            messages: List.unmodifiable(messages),
          ),
        );
      }
    } catch (error) {
      emit(
        ChattingCubitError(
          error.toString(),
          messages: List.unmodifiable(messages),
        ),
      );
    }
  }

  void _handleMessages(
    network.ChattingNetworkResult<List<MessageEntity>> result,
  ) {
    if (result is network.ChattingSuccess<List<MessageEntity>>) {
      messages = result.data ?? [];
      emit(ChattingLoaded(messages));
    } else if (result is network.ChattingError<List<MessageEntity>>) {
      emit(ChattingCubitError(result.message, messages: messages));
    }
  }

  @override
  Future<void> close() async {
    await _messagesSubscription?.cancel();
    return super.close();
  }
}
