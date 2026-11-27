import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/repo_abst/tickets_repo_abst.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';
import 'package:motory_project/features/feat_customer_service_screens/network/ticket_network.dart';

@injectable
class GetAllTicketsUseCase {
  final TicketsRepoAbst repo;
  GetAllTicketsUseCase(this.repo);

  Future<TicketNetworkResult<List<TicketsEntity>>> execute() {
    return repo.getAllTickets();
  }
}
