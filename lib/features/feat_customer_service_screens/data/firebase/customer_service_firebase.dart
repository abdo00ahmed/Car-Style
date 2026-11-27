import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_service_screens/data/tickets_dto/tickets_dto.dart';
import 'package:motory_project/features/feat_chatting/data/messages_dto/messages_dto.dart';
import 'package:motory_project/features/feat_customer_service_screens/network/ticket_network.dart';

@injectable
class CustomerServiceFirebase {
  static CollectionReference<TicketsDto> getCollectionTickets() {
    return FirebaseFirestore.instance
        .collection("tickets")
        .withConverter(
          fromFirestore: (snapshot, _) =>
              TicketsDto.fromFirebase(snapshot.data()!),
          toFirestore: (ticket, _) => ticket.toFirebase(),
        );
  }

  Future<TicketNetworkResult<bool>> addTicket(TicketsDto ticket) async {
    try {
      final docRef = getCollectionTickets().doc();
      final ticketWithId = ticket.copyWith(id: docRef.id);
      await docRef.set(ticketWithId);
      return TicketSuccess(true);
    } on Exception catch (e) {
      return TicketError("Failed to add ticket: ${e.toString()}");
    }
  }

  Future<TicketNetworkResult<List<TicketsDto>>> getAllTickets() async {
    try {
      final querySnapshot = await getCollectionTickets().get();
      return TicketSuccess(
        querySnapshot.docs.map((doc) => doc.data()).toList(),
      );
    } on Exception catch (e) {
      return TicketError("Failed to fetch tickets: ${e.toString()}");
    }
  }

  Future<TicketNetworkResult<List<TicketsDto>>> getTicketsByAgent(
    String agent,
  ) async {
    try {
      final querySnapshot = await getCollectionTickets()
          .where('agent', isEqualTo: agent)
          .get();
      return TicketSuccess(
        querySnapshot.docs.map((doc) => doc.data()).toList(),
      );
    } on Exception catch (e) {
      return TicketError("Failed to fetch tickets: ${e.toString()}");
    }
  }

  Future<TicketNetworkResult<List<TicketsDto>>> getTicketsByCustomer(
    String customer,
  ) async {
    try {
      final querySnapshot = await getCollectionTickets()
          .where('customer', isEqualTo: customer)
          .get();
      return TicketSuccess(
        querySnapshot.docs.map((doc) => doc.data()).toList(),
      );
    } on Exception catch (e) {
      return TicketError("Failed to fetch tickets: ${e.toString()}");
    }
  }

  Future<TicketNetworkResult<List<TicketsDto>>> getTicketsByStatus(
    String status,
  ) async {
    try {
      final querySnapshot = await getCollectionTickets()
          .where('status', isEqualTo: status)
          .get();
      return TicketSuccess(
        querySnapshot.docs.map((doc) => doc.data()).toList(),
      );
    } on Exception catch (e) {
      return TicketError("Failed to fetch tickets: ${e.toString()}");
    }
  }

  Future<TicketNetworkResult<bool>> updateTicketStatus(
    TicketsDto ticket,
    String? newStatus,
  ) async {
    if (ticket.id == null) {
      return TicketError("Ticket ID is null. Cannot update ticket.");
    }
    try {
      await getCollectionTickets()
          .doc(ticket.id)
          .update(ticket.toFirebase()..['status'] = newStatus);
      return TicketSuccess(true);
    } on Exception catch (e) {
      return TicketError("Failed to update ticket status: ${e.toString()}");
    }
  }

  Future<TicketNetworkResult<bool>> updateTicketAgent(
    TicketsDto ticket,
    String? newAgent,
  ) async {
    if (ticket.id == null) {
      return TicketError("Ticket ID is null. Cannot update ticket.");
    }
    try {
      await getCollectionTickets()
          .doc(ticket.id)
          .update(ticket.toFirebase()..['agent'] = newAgent);
        return TicketSuccess(true);
    } on Exception catch (e) {
      return TicketError("Failed to update ticket agent: ${e.toString()}");
    }
  }

  Future<TicketNetworkResult<bool>> deleteTicket(String ticketId) async {
    try {
      await getCollectionTickets().doc(ticketId).delete();
      return TicketSuccess(true);
    } on Exception catch (e) {
      return TicketError("Failed to delete ticket: ${e.toString()}");
    }
  }
}
