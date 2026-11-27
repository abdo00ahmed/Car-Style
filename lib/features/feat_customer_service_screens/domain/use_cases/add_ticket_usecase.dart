import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_service_screens/data/tickets_dto/tickets_dto.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/repo_abst/tickets_repo_abst.dart';
import 'package:motory_project/features/feat_customer_service_screens/network/ticket_network.dart';

/// Use case: Create a new ticket
/// Actor: customer or agent
/// Trigger: submit new issue
/// Outcome: persists ticket and returns success flag
@injectable
class AddTicketUseCase {
  final TicketsRepoAbst repo;
  AddTicketUseCase(this.repo);

  Future<TicketNetworkResult<bool>> execute(TicketsDto dto) {
    return repo.addTicket(dto);
  }
}
