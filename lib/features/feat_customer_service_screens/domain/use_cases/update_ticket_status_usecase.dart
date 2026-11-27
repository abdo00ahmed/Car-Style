import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_service_screens/data/tickets_dto/tickets_dto.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/repo_abst/tickets_repo_abst.dart';
import 'package:motory_project/features/feat_customer_service_screens/network/ticket_network.dart';

@injectable
class UpdateTicketStatusUseCase {
  final TicketsRepoAbst repo;
  UpdateTicketStatusUseCase(this.repo);

  Future<TicketNetworkResult<bool>> execute(TicketsDto dto, String? newStatus) {
    return repo.updateTicketStatus(dto, newStatus);
  }
}
