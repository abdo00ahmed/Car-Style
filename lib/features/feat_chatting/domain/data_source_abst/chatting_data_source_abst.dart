import 'package:motory_project/features/feat_chatting/data/messages_dto/messages_dto.dart';
import 'package:motory_project/features/feat_chatting/domain/message_entity/message_entity.dart';
import 'package:motory_project/features/feat_chatting/network/chatting_network.dart';

abstract class ChattingDataSourceAbst {
  Stream<ChattingNetworkResult<List<MessageEntity>>> getMessagesByTicketId(
    String ticketId,
  );
  Future<ChattingNetworkResult<bool>> sendMessage(
    String ticketId,
    MessagesDto message,
  );
  Future<ChattingNetworkResult<bool>> deleteMessage(MessagesDto message);
  Future<ChattingNetworkResult<bool>> updateMessageStatus(
    MessagesDto message,
    String status,
  );
}
