import 'package:motory_project/features/feat_chatting/domain/message_entity/message_entity.dart';

sealed class ChattingState {}

class ChattingInitial extends ChattingState {}

class ChattingLoading extends ChattingState {}

class ChattingLoaded extends ChattingState {
  final List<MessageEntity> messages;

  ChattingLoaded(this.messages);
}

class ChattingSending extends ChattingState {
  final List<MessageEntity> messages;

  ChattingSending(this.messages);
}

class ChattingCubitError extends ChattingState {
  final String message;
  final List<MessageEntity> messages;

  ChattingCubitError(this.message, {this.messages = const []});
}
