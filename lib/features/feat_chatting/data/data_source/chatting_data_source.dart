import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_chatting/data/firebase/chatting_firebase.dart';
import 'package:motory_project/features/feat_chatting/data/messages_dto/messages_dto.dart';
import 'package:motory_project/features/feat_chatting/domain/data_source_abst/chatting_data_source_abst.dart';
import 'package:motory_project/features/feat_chatting/domain/message_entity/message_entity.dart';
import 'package:motory_project/features/feat_chatting/network/chatting_network.dart';

@Injectable(as: ChattingDataSourceAbst)
class ChattingDataSource implements ChattingDataSourceAbst {
  final MessagesFirebase _messagesFirebase;

  ChattingDataSource(this._messagesFirebase);

  @override
  Stream<ChattingNetworkResult<List<MessageEntity>>> getMessagesByTicketId(
    String ticketId,
  ) {
    return _messagesFirebase.fetchMessages(ticketId).map((result) {
      if (result is ChattingSuccess<List<MessagesDto>>) {
        final entityList =
            result.data?.map((dto) => dto.toEntity()).toList() ?? [];
        return ChattingSuccess(entityList);
      } else if (result is ChattingError<List<MessagesDto>>) {
        return ChattingError(result.message);
      }
      return ChattingError('Unknown error fetching messages');
    });
  }

  @override
  Future<ChattingNetworkResult<bool>> sendMessage(
    String ticketId,
    MessagesDto message,
  ) {
    return _messagesFirebase.sendMessage(ticketId, message);
  }

  @override
  Future<ChattingNetworkResult<bool>> deleteMessage(MessagesDto message) {
    return _messagesFirebase.deleteMessage(message);
  }

  @override
  Future<ChattingNetworkResult<bool>> updateMessageStatus(
    MessagesDto message,
    String status,
  ) {
    return _messagesFirebase.updateMessageStatus(message, status);
  }
}
