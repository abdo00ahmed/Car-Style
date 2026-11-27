import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_service_screens/data/firebase/customer_service_firebase.dart';
import 'package:motory_project/features/feat_customer_service_screens/data/tickets_dto/tickets_dto.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/data_source_abst/data_source_abst.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';
import 'package:motory_project/features/feat_customer_service_screens/network/ticket_network.dart';

@Injectable(as: TicketDataSourceAbstract)
class TicketsDataSource implements TicketDataSourceAbstract {
  CustomerServiceFirebase _customerServiceFirebase;
  TicketsDataSource(this._customerServiceFirebase);
  @override
  Future<TicketNetworkResult<bool>> addTicket(TicketsDto ticket) async {
    try {
      await _customerServiceFirebase.addTicket(ticket);
      return TicketSuccess(true);
    } on Exception catch (e) {
      return TicketError("Failed to add ticket: ${e.toString()}");
    }
  }

  @override
  Future<TicketNetworkResult<bool>> deleteTicket(String ticketId) async {
    try {
      await _customerServiceFirebase.deleteTicket(ticketId);
      return TicketSuccess(true);
    } on Exception catch (e) {
      return TicketError("Failed to delete ticket: ${e.toString()}");
    }
  }

  @override
  Future<TicketNetworkResult<List<TicketsEntity>>> getAllTickets() async {
    final result = await _customerServiceFirebase.getAllTickets();
    if (result is TicketSuccess<List<TicketsDto>>) {
      final resultListEntity = result.data?.map((e) => e.toEntity()).toList();
      return TicketSuccess(resultListEntity);
    } else if (result is TicketError<List<TicketsDto>>) {
      return TicketError(result.message);
    } else {
      return TicketError(" Unkown Error fetching all tickets ");
    }
  }

  @override
  Future<TicketNetworkResult<List<TicketsEntity>>> getTicketsByAgent(
    String agent,
  ) async {
    final result = await _customerServiceFirebase.getTicketsByAgent(agent);
    if (result is TicketSuccess<List<TicketsDto>>) {
      final resultListEntity = result.data?.map((e) => e.toEntity()).toList();
      return TicketSuccess(resultListEntity);
    } else if (result is TicketError<List<TicketsDto>>) {
      return TicketError(result.message);
    } else {
      return TicketError(" Unkown Error fetching all tickets ");
    }
  }

  @override
  Future<TicketNetworkResult<List<TicketsEntity>>> getTicketsByCustomer(
    String customer,
  ) async {
    final result = await _customerServiceFirebase.getTicketsByCustomer(
      customer,
    );
    if (result is TicketSuccess<List<TicketsDto>>) {
      final resultListEntity = result.data?.map((e) => e.toEntity()).toList();
      return TicketSuccess(resultListEntity);
    } else if (result is TicketError<List<TicketsDto>>) {
      return TicketError(result.message);
    } else {
      return TicketError(" Unkown Error fetching all tickets ");
    }
  }

  @override
  Future<TicketNetworkResult<List<TicketsEntity>>> getTicketsByStatus(
    String status,
  ) async {
    final result = await _customerServiceFirebase.getTicketsByStatus(status);
    if (result is TicketSuccess<List<TicketsDto>>) {
      final resultListEntity = result.data?.map((e) => e.toEntity()).toList();
      return TicketSuccess(resultListEntity);
    } else if (result is TicketError<List<TicketsDto>>) {
      return TicketError(result.message);
    } else {
      return TicketError(" Unkown Error fetching all tickets ");
    }
  }

  @override
  Future<TicketNetworkResult<bool>> updateTicketAgent(
    TicketsDto ticket,
    String? newAgent,
  ) async {
    final result = await _customerServiceFirebase.updateTicketAgent(
      ticket,
      newAgent,
    );
    if (result is TicketSuccess<bool>) {
      return TicketSuccess(result.data);
    } else if (result is TicketError<bool>) {
      return TicketError(result.message);
    } else {
      return TicketError(" Unknown error updating ticket agent ");
    }
  }

  @override
  Future<TicketNetworkResult<bool>> updateTicketStatus(
    TicketsDto ticket,
    String? newStatus,
  ) async {
    final result = await _customerServiceFirebase.updateTicketStatus(
      ticket,
      newStatus,
    );
    if (result is TicketSuccess<bool>) {
      return TicketSuccess(result.data);
    } else if (result is TicketError<bool>) {
      return TicketError(result.message);
    } else {
      return TicketError(" Unknown error updating ticket status ");
    }
  }
}
