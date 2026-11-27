import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/repo_abst/tickets_repo_abst.dart';
import 'package:motory_project/features/feat_customer_service_screens/network/ticket_network.dart';

@injectable
class DeleteTicketUseCase {
  final TicketsRepoAbst repo;
  DeleteTicketUseCase(this.repo);

  Future<TicketNetworkResult<bool>> execute(String ticketId) {
    return repo.deleteTicket(ticketId);
  }
}
