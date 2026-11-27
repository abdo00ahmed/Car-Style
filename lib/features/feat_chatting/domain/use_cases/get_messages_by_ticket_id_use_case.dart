import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_chatting/domain/message_entity/message_entity.dart';
import 'package:motory_project/features/feat_chatting/domain/rebo_abst/chatting_repo_abst.dart';
import 'package:motory_project/features/feat_chatting/network/chatting_network.dart';

@injectable
class GetMessagesByTicketIdUseCase {
  final ChattingRepoAbst repo;

  GetMessagesByTicketIdUseCase(this.repo);

  Stream<ChattingNetworkResult<List<MessageEntity>>> execute(String ticketId) {
    return repo.getMessagesByTicketId(ticketId);
  }
}
