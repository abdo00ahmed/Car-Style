import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_chatting/data/messages_dto/messages_dto.dart';
import 'package:motory_project/features/feat_chatting/domain/rebo_abst/chatting_repo_abst.dart';
import 'package:motory_project/features/feat_chatting/network/chatting_network.dart';

@injectable
class UpdateMessageStatusUseCase {
  final ChattingRepoAbst repo;

  UpdateMessageStatusUseCase(this.repo);

  Future<ChattingNetworkResult<bool>> execute(
    MessagesDto message,
    String status,
  ) {
    return repo.updateMessageStatus(message, status);
  }
}
