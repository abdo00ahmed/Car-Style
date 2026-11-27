import 'package:motory_project/features/feat_customer_service_screens/data/tickets_dto/tickets_dto.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';
import 'package:motory_project/features/feat_customer_service_screens/network/ticket_network.dart';

abstract class TicketDataSourceAbstract {
  Future<TicketNetworkResult<List<TicketsEntity>>> getAllTickets();
  Future<TicketNetworkResult<List<TicketsEntity>>> getTicketsByAgent(
    String agent,
  );
  Future<TicketNetworkResult<List<TicketsEntity>>> getTicketsByCustomer(
    String customer,
  );
  Future<TicketNetworkResult<List<TicketsEntity>>> getTicketsByStatus(
    String status,
  );
  Future<TicketNetworkResult<bool>> addTicket(TicketsDto ticket);
  Future<TicketNetworkResult<bool>> updateTicketStatus(
    TicketsDto ticket,
    String? newStatus,
  );
  Future<TicketNetworkResult<bool>> updateTicketAgent(
    TicketsDto ticket,
    String? newAgent,
  );
  Future<TicketNetworkResult<bool>> deleteTicket(String ticketId);
}
