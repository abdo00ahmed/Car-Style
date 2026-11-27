import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_service_screens/data/tickets_dto/tickets_dto.dart';

import 'package:motory_project/features/feat_customer_service_screens/domain/data_source_abst/data_source_abst.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/repo_abst/tickets_repo_abst.dart';
import 'package:motory_project/features/feat_customer_service_screens/network/ticket_network.dart';

@Injectable(as: TicketsRepoAbst)
class TicketsRepo implements TicketsRepoAbst {
  TicketDataSourceAbstract _ticketsDataSource;
  TicketsRepo(this._ticketsDataSource);
  @override
  Future<TicketNetworkResult<bool>> addTicket(TicketsDto ticket) async {
    try {
      final result = await _ticketsDataSource.addTicket(ticket);
      return result;
    } on Exception catch (e) {
      return TicketError("Failed to add ticket: ${e.toString()}");
    }
  }

  @override
  Future<TicketNetworkResult<bool>> deleteTicket(String ticketId) async {
    return _ticketsDataSource.deleteTicket(ticketId);
  }

  @override
  Future<TicketNetworkResult<List<TicketsEntity>>> getAllTickets() async {
    return _ticketsDataSource.getAllTickets();
  }

  @override
  Future<TicketNetworkResult<List<TicketsEntity>>> getTicketsByAgent(
    String agent,
  ) async {
    return _ticketsDataSource.getTicketsByAgent(agent);
  }

  @override
  Future<TicketNetworkResult<List<TicketsEntity>>> getTicketsByCustomer(
    String customer,
  ) async {
    return _ticketsDataSource.getTicketsByCustomer(customer);
  }

  @override
  Future<TicketNetworkResult<List<TicketsEntity>>> getTicketsByStatus(
    String status,
  ) async {
    return _ticketsDataSource.getTicketsByStatus(status);
  }

  @override
  Future<TicketNetworkResult<bool>> updateTicketAgent(
    TicketsDto ticket,
    String? newAgent,
  ) async {
    return _ticketsDataSource.updateTicketAgent(ticket, newAgent);
  }

  @override
  Future<TicketNetworkResult<bool>> updateTicketStatus(
    TicketsDto ticket,
    String? newStatus,
  ) async {
    return _ticketsDataSource.updateTicketStatus(ticket, newStatus);
  }
}
