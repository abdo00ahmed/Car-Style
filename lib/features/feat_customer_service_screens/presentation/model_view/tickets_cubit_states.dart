import 'package:motory_project/features/feat_customer_service_screens/domain/tickets_entity/tickets_entity.dart';

sealed class TicketsState {}

class TicketsInitial extends TicketsState {}

class TicketsLoading extends TicketsState {}

class TicketsError extends TicketsState {
  final String message;
  TicketsError(this.message);
}

// Generic compatibility state
class AllTicketsLoaded extends TicketsState {
  final List<TicketsEntity> tickets;
  AllTicketsLoaded(this.tickets);
}

// ===== 1. Get all tickets =====
class GetAllTicketsSuccessState extends TicketsState {
  final List<TicketsEntity> tickets;
  GetAllTicketsSuccessState({required this.tickets});
}

// ===== 2. Get tickets by agent =====
class GetTicketsByAgentSuccessState extends TicketsState {
  final List<TicketsEntity> tickets;
  GetTicketsByAgentSuccessState({required this.tickets});
}

// ===== 3. Get tickets by customer =====
class GetTicketsByCustomerSuccessState extends TicketsState {
  final List<TicketsEntity> tickets;
  GetTicketsByCustomerSuccessState({required this.tickets});
}

// ===== 4. Get tickets by status =====
class GetTicketsByStatusSuccessState extends TicketsState {
  final List<TicketsEntity> tickets;
  GetTicketsByStatusSuccessState({required this.tickets});
}

// ===== 5. Add ticket =====
class AddTicketSuccessState extends TicketsState {
  final bool success;
  AddTicketSuccessState({required this.success});
}

// ===== 6. Update ticket status =====
class UpdateTicketStatusSuccessState extends TicketsState {
  final bool success;
  UpdateTicketStatusSuccessState({required this.success});
}

// ===== 7. Update ticket agent =====
class UpdateTicketAgentSuccessState extends TicketsState {
  final bool success;
  UpdateTicketAgentSuccessState({required this.success});
}

// ===== 8. Delete ticket =====
class DeleteTicketSuccessState extends TicketsState {
  final bool success;
  DeleteTicketSuccessState({required this.success});
}
