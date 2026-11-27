import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_chatting/data/messages_dto/messages_dto.dart';
import 'package:motory_project/features/feat_chatting/domain/rebo_abst/chatting_repo_abst.dart';
import 'package:motory_project/features/feat_chatting/network/chatting_network.dart';

@injectable
class SendMessageUseCase {
  final ChattingRepoAbst repo;

  SendMessageUseCase(this.repo);

  Future<ChattingNetworkResult<bool>> execute(
    String ticketId,
    MessagesDto message,
  ) {
    return repo.sendMessage(ticketId, message);
  }
}
