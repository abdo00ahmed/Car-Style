import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_chatting/data/messages_dto/messages_dto.dart';
import 'package:motory_project/features/feat_chatting/domain/data_source_abst/chatting_data_source_abst.dart';
import 'package:motory_project/features/feat_chatting/domain/message_entity/message_entity.dart';
import 'package:motory_project/features/feat_chatting/domain/rebo_abst/chatting_repo_abst.dart';
import 'package:motory_project/features/feat_chatting/network/chatting_network.dart';

@Injectable(as: ChattingRepoAbst)
class ChattingRepo implements ChattingRepoAbst {
  final ChattingDataSourceAbst _dataSource;

  ChattingRepo(this._dataSource);

  @override
  Stream<ChattingNetworkResult<List<MessageEntity>>> getMessagesByTicketId(
    String ticketId,
  ) => _dataSource.getMessagesByTicketId(ticketId);

  @override
  Future<ChattingNetworkResult<bool>> sendMessage(
    String ticketId,
    MessagesDto message,
  ) => _dataSource.sendMessage(ticketId, message);

  @override
  Future<ChattingNetworkResult<bool>> deleteMessage(MessagesDto message) =>
      _dataSource.deleteMessage(message);

  @override
  Future<ChattingNetworkResult<bool>> updateMessageStatus(
    MessagesDto message,
    String status,
  ) => _dataSource.updateMessageStatus(message, status);
}
