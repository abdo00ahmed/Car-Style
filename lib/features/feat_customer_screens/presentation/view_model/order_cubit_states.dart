import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';

sealed class OrderCubitStates {}

class OrderInitialState extends OrderCubitStates {}

class OrderLoadingState extends OrderCubitStates {}

class OrderErrorState extends OrderCubitStates {
  final String message;
  OrderErrorState({required this.message});
}

// ===== Get Orders By Customer =====
class GetOrdersByCustomerSuccessState extends OrderCubitStates {
  final List<OrderEntity> orders;
  GetOrdersByCustomerSuccessState({required this.orders});
}

// ===== Get Orders By Mechanician =====
class GetOrdersByMechanicianSuccessState extends OrderCubitStates {
  final List<OrderEntity> orders;
  GetOrdersByMechanicianSuccessState({required this.orders});
}

// ===== Get All Orders =====
class GetAllOrdersSuccessState extends OrderCubitStates {
  final List<OrderEntity> orders;
  GetAllOrdersSuccessState({required this.orders});
}

// ===== Get Pending Orders =====
class GetPendingOrdersSuccessState extends OrderCubitStates {
  final List<OrderEntity> orders;
  GetPendingOrdersSuccessState({required this.orders});
}

// ===== Get OnProgress Orders =====
class GetOnProgressOrdersSuccessState extends OrderCubitStates {
  final List<OrderEntity> orders;
  GetOnProgressOrdersSuccessState({required this.orders});
}

// ===== Get Completed Orders =====
class GetCompletedOrdersSuccessState extends OrderCubitStates {
  final List<OrderEntity> orders;
  GetCompletedOrdersSuccessState({required this.orders});
}

// ===== Add Order =====
class AddOrderSuccessState extends OrderCubitStates {
  final OrderEntity order;
  AddOrderSuccessState({required this.order});
}

// ===== Cancel Order =====
class CancelOrderSuccessState extends OrderCubitStates {
  final OrderEntity order;
  CancelOrderSuccessState({required this.order});
}

// ===== Update Order Status =====
class UpdateOrderSuccessState extends OrderCubitStates {
  final OrderEntity order;
  UpdateOrderSuccessState({required this.order});
}

// ===== Update Mechanic =====
class UpdateMechanicSuccessState extends OrderCubitStates {
  final OrderEntity order;
  UpdateMechanicSuccessState({required this.order});
}
