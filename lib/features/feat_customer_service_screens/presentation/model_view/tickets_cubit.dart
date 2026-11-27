import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_service_screens/data/tickets_dto/tickets_dto.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/add_ticket_usecase.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/delete_ticket_usecase.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/get_all_tickets_usecase.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/get_tickets_by_agent_usecase.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/get_tickets_by_customer_usecase.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/get_tickets_by_status_usecase.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/update_ticket_agent_usecase.dart';
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/update_ticket_status_usecase.dart';
import 'package:motory_project/features/feat_customer_service_screens/network/ticket_network.dart';
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit_states.dart';
import 'package:motory_project/features/feat_notification/data/api/send_notification_request_api.dart';

@injectable
class TicketsCubit extends Cubit<TicketsState> {
  final AddTicketUseCase addTicketUseCase;
  final DeleteTicketUseCase deleteTicketUseCase;
  final GetAllTicketsUseCase getAllTicketsUseCase;
  final GetTicketsByAgentUseCase getTicketsByAgentUseCase;
  final GetTicketsByCustomerUseCase getTicketsByCustomerUseCase;
  final GetTicketsByStatusUseCase getTicketsByStatusUseCase;
  final UpdateTicketAgentUseCase updateTicketAgentUseCase;
  final UpdateTicketStatusUseCase updateTicketStatusUseCase;
  final SendNotificationRequestApi sendNotificationRequestApi;

  TicketsCubit(
    this.addTicketUseCase,
    this.deleteTicketUseCase,
    this.getAllTicketsUseCase,
    this.getTicketsByAgentUseCase,
    this.getTicketsByCustomerUseCase,
    this.getTicketsByStatusUseCase,
    this.updateTicketAgentUseCase,
    this.updateTicketStatusUseCase,
    this.sendNotificationRequestApi,
  ) : super(TicketsInitial());

  List<TicketsEntity> ticketsList = [];
  String currentFilter = 'all';

  Future<void> intend({
    required TicketsIntent event,
    TicketsDto? dto,

    String? status,
    String? ticketId,
    String? newStatus,
    String? newAgent,
  }) async {
    if (event is GetAllTicketsIntent) {
      await _loadAllTickets();
    } else if (event is GetTicketsByAgentIntent) {
      await _loadTicketsByAgent();
    } else if (event is GetTicketsByCustomerIntent) {
      final id = FirebaseAuth.instance.currentUser?.uid;
      await _loadTicketsByCustomer(id ?? '');
    } else if (event is GetTicketsByStatusIntent) {
      await _loadTicketsByStatus(status ?? '');
    } else if (event is AddTicketIntent) {
      await _addTicket(
        dto ??
            TicketsDto(
              agent: '',
              opendAt: DateTime.now(),
              closedAt: null,
              customer: '',
              desc: '',
              id: '',
              priority: '',
              status: TicketStatus.waitingForAgent,
              type: '',
              messages: [],
              title: '',
            ),
      );
    } else if (event is UpdateTicketStatusIntent) {
      await _updateTicketStatus(
        dto ??
            TicketsDto(
              agent: '',
              opendAt: DateTime.now(),
              closedAt: null,
              customer: '',
              desc: '',
              id: '',
              priority: '',
              status: '',
              type: '',
              messages: [],
              title: '',
            ),
        newStatus ?? '',
      );
    } else if (event is UpdateTicketAgentIntent) {
      await _updateTicketAgent(
        dto ??
            TicketsDto(
              agent: '',
              opendAt: DateTime.now(),
              closedAt: null,
              customer: '',
              desc: '',
              id: '',
              priority: '',
              status: '',
              type: '',
              messages: [],
              title: '',
            ),
        newAgent ?? '',
      );
    } else if (event is DeleteTicketIntent) {
      await _deleteTicket(ticketId ?? '');
    }
  }

  Future<void> refresh() async {
    if (currentFilter == 'all') {
      await _loadAllTickets();
    } else if (currentFilter == 'agent') {
      await _loadTicketsByAgent();
    } else if (currentFilter == 'customer') {
      final id = FirebaseAuth.instance.currentUser?.uid;
      await _loadTicketsByCustomer(id ?? '');
    } else if (currentFilter == 'status') {
      await _loadTicketsByStatus('');
    }
  }

  Future<void> _loadAllTickets() async {
    emit(TicketsLoading());
    try {
      final result = await getAllTicketsUseCase.execute();
      if (result is TicketSuccess<List<TicketsEntity>>) {
        final data = result.data;
        ticketsList = data ?? [];
        currentFilter = 'all';
        emit(GetAllTicketsSuccessState(tickets: ticketsList));
      } else if (result is TicketError<List<TicketsEntity>>) {
        emit(TicketsError(result.message));
      } else {
        emit(TicketsError('Unknown error fetching all tickets'));
      }
    } catch (e) {
      emit(TicketsError(e.toString()));
    }
  }

  Future<void> _loadTicketsByAgent() async {
    final id = FirebaseAuth.instance.currentUser?.uid;
    emit(TicketsLoading());
    try {
      final result = await getTicketsByAgentUseCase.execute(id ?? '');
      if (result is TicketSuccess<List<TicketsEntity>>) {
        final data = result.data;
        ticketsList = data ?? [];
        currentFilter = 'agent';
        emit(GetTicketsByAgentSuccessState(tickets: ticketsList));
      } else if (result is TicketError<List<TicketsEntity>>) {
        emit(TicketsError(result.message));
      } else {
        emit(TicketsError('Unknown error fetching tickets by agent'));
      }
    } catch (e) {
      emit(TicketsError(e.toString()));
    }
  }

  Future<void> _loadTicketsByCustomer(String customerId) async {
    emit(TicketsLoading());
    try {
      final result = await getTicketsByCustomerUseCase.execute(customerId);
      if (result is TicketSuccess<List<TicketsEntity>>) {
        final data = result.data;
        ticketsList = data ?? [];
        currentFilter = 'customer';
        emit(GetTicketsByCustomerSuccessState(tickets: ticketsList));
      } else if (result is TicketError<List<TicketsEntity>>) {
        emit(TicketsError(result.message));
      } else {
        emit(TicketsError('Unknown error fetching tickets by customer'));
      }
    } catch (e) {
      emit(TicketsError(e.toString()));
    }
  }

  Future<void> _loadTicketsByStatus(String status) async {
    emit(TicketsLoading());
    try {
      final result = await getTicketsByStatusUseCase.execute(status);
      if (result is TicketSuccess<List<TicketsEntity>>) {
        final data = result.data;
        ticketsList = data ?? [];
        currentFilter = 'status';
        emit(GetTicketsByStatusSuccessState(tickets: ticketsList));
      } else if (result is TicketError<List<TicketsEntity>>) {
        emit(TicketsError(result.message));
      } else {
        emit(TicketsError('Unknown error fetching tickets by status'));
      }
    } catch (e) {
      emit(TicketsError(e.toString()));
    }
  }

  Future<void> _addTicket(TicketsDto dto) async {
    emit(TicketsLoading());
    try {
      dto = dto.copyWith(
        customer: FirebaseAuth.instance.currentUser?.uid ?? '',
        status: TicketStatus.waitingForAgent,
      );
      final result = await addTicketUseCase.execute(dto);
      if (result is TicketSuccess<bool>) {
        final success = result.data!;
        await _notifyAgentsAboutNewTicket(dto);
        emit(AddTicketSuccessState(success: success));
      } else if (result is TicketError<bool>) {
        emit(TicketsError(result.message));
      } else {
        emit(TicketsError('Unknown error adding ticket'));
      }
    } catch (e) {
      emit(TicketsError(e.toString()));
    }
  }

  Future<void> _updateTicketStatus(TicketsDto dto, String newStatus) async {
    emit(TicketsLoading());
    try {
      final normalizedStatus = TicketStatus.normalize(newStatus);
      final now = DateTime.now();
      final updatedDto = dto.copyWith(
        status: normalizedStatus,
        opendAt: normalizedStatus == TicketStatus.opened ? now : dto.opendAt,
        closedAt: normalizedStatus == TicketStatus.closed ? now : dto.closedAt,
      );
      final result = await updateTicketStatusUseCase.execute(
        updatedDto,
        normalizedStatus,
      );
      if (result is TicketSuccess<bool>) {
        final success = result.data!;
        if (normalizedStatus == TicketStatus.escalated) {
          await _notifyAdminsAboutEscalatedTicket(updatedDto);
        } else {
          await _notifyCustomerAboutStatusChange(updatedDto);
        }
        emit(UpdateTicketStatusSuccessState(success: success));
      } else if (result is TicketError<bool>) {
        emit(TicketsError(result.message));
      } else {
        emit(TicketsError('Unknown error updating ticket status'));
      }
    } catch (e) {
      emit(TicketsError(e.toString()));
    }
  }

  Future<void> _updateTicketAgent(TicketsDto dto, String newAgent) async {
    emit(TicketsLoading());
    try {
      final updatedDto = dto.copyWith(agent: newAgent);
      final result = await updateTicketAgentUseCase.execute(
        updatedDto,
        newAgent,
      );
      if (result is TicketSuccess<bool>) {
        final success = result.data!;
        await _notifyAgentAboutAssignment(updatedDto);
        emit(UpdateTicketAgentSuccessState(success: success));
      } else if (result is TicketError<bool>) {
        emit(TicketsError(result.message));
      } else {
        emit(TicketsError('Unknown error updating ticket agent'));
      }
    } catch (e) {
      emit(TicketsError(e.toString()));
    }
  }

  Future<void> _notifyAgentsAboutNewTicket(TicketsDto ticket) async {
    try {
      await sendNotificationRequestApi.sendToUsersByRole(
        role: 'customer_service',
        title: 'New ticket in the queue',
        body: ticket.title ?? 'A new customer ticket needs attention.',
        data: {'ticketId': ticket.id ?? '', 'type': 'new_ticket'},
      );
    } catch (_) {}
  }

  Future<void> _notifyAdminsAboutEscalatedTicket(TicketsDto ticket) async {
    try {
      await sendNotificationRequestApi.sendToUsersByRole(
        role: 'admin',
        title: 'Ticket escalated',
        body: ticket.title ?? 'A ticket needs admin review.',
        data: {'ticketId': ticket.id ?? '', 'type': 'ticket_escalated'},
      );
    } catch (_) {}
  }

  Future<void> _notifyCustomerAboutStatusChange(TicketsDto ticket) async {
    try {
      await sendNotificationRequestApi.sendToUser(
        userId: ticket.customer ?? '',
        title: 'Ticket status updated',
        body: 'Your ticket is now ${ticket.status}.',
        data: {'ticketId': ticket.id ?? '', 'type': 'ticket_status_updated'},
      );
    } catch (_) {}
  }

  Future<void> _notifyAgentAboutAssignment(TicketsDto ticket) async {
    final agentId = ticket.agent;
    if (agentId == null || agentId.isEmpty) return;

    try {
      await sendNotificationRequestApi.sendToUser(
        userId: agentId,
        title: 'Ticket assigned to you',
        body: ticket.title ?? 'A ticket was assigned to you.',
        data: {'ticketId': ticket.id ?? '', 'type': 'ticket_assigned'},
      );
    } catch (_) {}
  }

  Future<void> _deleteTicket(String ticketId) async {
    emit(TicketsLoading());
    try {
      final result = await deleteTicketUseCase.execute(ticketId);
      if (result is TicketSuccess<bool>) {
        final success = result.data!;
        emit(DeleteTicketSuccessState(success: success));
      } else if (result is TicketError<bool>) {
        emit(TicketsError(result.message));
      } else {
        emit(TicketsError('Unknown error deleting ticket'));
      }
    } catch (e) {
      emit(TicketsError(e.toString()));
    }
  }
}

sealed class TicketsIntent {}

class GetAllTicketsIntent extends TicketsIntent {}

class GetTicketsByAgentIntent extends TicketsIntent {}

class GetTicketsByCustomerIntent extends TicketsIntent {}

class GetTicketsByStatusIntent extends TicketsIntent {}

class AddTicketIntent extends TicketsIntent {}

class UpdateTicketStatusIntent extends TicketsIntent {}

class UpdateTicketAgentIntent extends TicketsIntent {}

class DeleteTicketIntent extends TicketsIntent {}
