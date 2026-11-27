import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_dto/order_dto.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/domain/order_use_case/add_order_use_case.dart';
import 'package:motory_project/features/feat_customer_screens/domain/order_use_case/cancel_order_use_case.dart';
import 'package:motory_project/features/feat_customer_screens/domain/order_use_case/get_all_orders_use_case.dart';
import 'package:motory_project/features/feat_customer_screens/domain/order_use_case/update_mechanic_use_case.dart';
import 'package:motory_project/features/feat_customer_screens/domain/order_use_case/update_order_use_case.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit_states.dart';
import 'package:motory_project/features/feat_notification/data/api/send_notification_request_api.dart';
import 'package:motory_project/features/register_feature/data/DTO/register_dto.dart';
import 'package:motory_project/features/register_feature/data/firebase/register_firebase.dart';

@injectable
class OrderCubit extends Cubit<OrderCubitStates> {
  AddOrderUseCase addOrderUseCase;
  CancelOrderUseCase cancelOrderUseCase;
  GetAllOrdersUseCase getAllOrdersUseCase;
  UpdateOrderUseCase updateOrderUseCase;
  UpdateMechanicUseCase updateMechanicUseCase;
  SendNotificationRequestApi sendNotificationRequestApi;
  OrderCubit(
    this.addOrderUseCase,
    this.cancelOrderUseCase,
    this.getAllOrdersUseCase,
    this.updateOrderUseCase,
    this.updateMechanicUseCase,
    this.sendNotificationRequestApi,
  ) : super(OrderInitialState());

  Future<void> intend({
    double? price,
    String? type,
    String? orderId,
    required OrderIntend event,
    String? newStatus,
    List<OrderEntity>? orders,
    String? mechanicEmail,
    String? paymentMethod,
    String? paymentStatus,
    String? transactionId,
    String? vehicle,
    String? vehicleType,
    String? carName,
    String? carModel,
    String? address,
    String? phone,
    String? notes,
    List<OrderItemEntity>? items,
    List<String>? servicesIds,
  }) async {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';

    if (event is GetOrdersByCustomerIntend) {
      emit(OrderLoadingState());
      try {
        final allOrders = await getAllOrdersUseCase.execute();
        final customerOrders = getOrdersByCustomer(allOrders, email);
        emit(GetOrdersByCustomerSuccessState(orders: customerOrders));
      } catch (e) {
        emit(OrderErrorState(message: e.toString()));
      }
    } else if (event is GetOrdersByMechanicianIntend) {
      emit(OrderLoadingState());
      try {
        final allOrders = await getAllOrdersUseCase.execute();
        final mechanicOrders = getOrdersByMechanician(allOrders, email);
        emit(GetOrdersByMechanicianSuccessState(orders: mechanicOrders));
      } catch (e) {
        emit(OrderErrorState(message: e.toString()));
      }
    } else if (event is GetAllOrdersIntend) {
      emit(OrderLoadingState());
      try {
        final allOrders = await getAllOrdersUseCase.execute();
        emit(GetAllOrdersSuccessState(orders: allOrders));
      } catch (e) {
        emit(OrderErrorState(message: e.toString()));
      }
    } else if (event is AddOrderIntend) {
      emit(OrderLoadingState());
      try {
        String customerName =
            FirebaseAuth.instance.currentUser?.displayName ?? '';
        if (customerName.isEmpty) {
          final uid = FirebaseAuth.instance.currentUser?.uid;
          if (uid != null) {
            try {
              final userDto = await FirebaseFirestoreDatabase.getUserById(uid);
              customerName = userDto.userName ?? '';
            } catch (e) {
              // ignore
            }
          }
        }
        final dto = createOrderDTO(
          totalAmount: price,
          type: type,
          customerName: customerName,
          paymentMethod: paymentMethod,
          paymentStatus: paymentStatus,
          transactionId: transactionId,
          vehicle: vehicleType ?? vehicle,
          carName: carName,
          carModel: carModel,
          address: address,
          phone: phone,
          notes: notes,
          items: items,
          servicesIds: servicesIds,
        );
        final addedOrder = await addOrderUseCase.execute(dto);
        await _notifyAdminsAboutNewOrder(addedOrder);
        emit(AddOrderSuccessState(order: addedOrder));
      } catch (e) {
        emit(OrderErrorState(message: e.toString()));
      }
    } else if (event is CancelOrderIntend) {
      emit(OrderLoadingState());
      try {
        final canceledOrder = await cancelOrderUseCase.execute(email);
        emit(CancelOrderSuccessState(order: canceledOrder));
      } catch (e) {
        emit(OrderErrorState(message: e.toString()));
      }
    } else if (event is UpdateOrderIntend) {
      emit(OrderLoadingState());
      try {
        final updatedOrder = await updateOrderUseCase.execute(
          orderId ?? '',
          newStatus ?? '',
        );
        await _notifyCustomerAndAdminsAboutOrderUpdate(updatedOrder);
        emit(UpdateOrderSuccessState(order: updatedOrder));
      } catch (e) {
        emit(OrderErrorState(message: e.toString()));
        print('Error in UpdateOrderIntend: ${e.toString()}');
      }
    } else if (event is UpdateMechanicIntend) {
      emit(OrderLoadingState());
      try {
        final updatedOrder = await updateMechanicUseCase.execute(
          orderId ?? '',
          mechanicEmail ?? '',
        );
        await _notifyTechnicianAboutAssignment(updatedOrder, mechanicEmail);
        emit(UpdateMechanicSuccessState(order: updatedOrder));
      } catch (e) {
        emit(OrderErrorState(message: e.toString()));
      }
    } else if (event is GetPendingOrdersIntend) {
      emit(OrderLoadingState());
      try {
        final pendingOrders = getPending(orders ?? []);
        emit(GetPendingOrdersSuccessState(orders: pendingOrders));
      } catch (e) {
        emit(OrderErrorState(message: e.toString()));
      }
    } else if (event is GetOnProgressOrdersIntend) {
      emit(OrderLoadingState());
      try {
        final onProgressOrders = getOnProgress(orders ?? []);
        emit(GetOnProgressOrdersSuccessState(orders: onProgressOrders));
      } catch (e) {
        emit(OrderErrorState(message: e.toString()));
      }
    } else if (event is GetCompletedOrdersIntend) {
      emit(OrderLoadingState());
      try {
        final completedOrders = getCompleted(orders ?? []);
        emit(GetCompletedOrdersSuccessState(orders: completedOrders));
      } catch (e) {
        emit(OrderErrorState(message: e.toString()));
      }
    }
  }

  // ===== Helper Methods =====

  List<OrderEntity> getOrdersByCustomer(
    List<OrderEntity> orders,
    String email,
  ) {
    return orders.where((order) => order.email == email).toList();
  }

  List<OrderEntity> getOrdersByMechanician(
    List<OrderEntity> orders,
    String mechanicEmail,
  ) {
    return orders.where((order) => order.mechanic == mechanicEmail).toList();
  }

  List<OrderEntity> getPending(List<OrderEntity> orders) {
    return orders.where((order) => order.status == 'pending').toList();
  }

  List<OrderEntity> getOnProgress(List<OrderEntity> orders) {
    return orders.where((order) => order.status == 'in_progress').toList();
  }

  List<OrderEntity> getCompleted(List<OrderEntity> orders) {
    return orders.where((order) => order.status == 'completed').toList();
  }

  OrderDTO createOrderDTO({
    double? totalAmount,
    String? type,
    String? customerName,
    String? paymentMethod,
    String? paymentStatus,
    String? transactionId,
    String? vehicle,
    String? carName,
    String? carModel,
    String? address,
    String? phone,
    String? notes,
    List<OrderItemEntity>? items,
    List<String>? servicesIds,
  }) {
    final email = FirebaseAuth.instance.currentUser?.email;
    final customer =
        customerName ?? FirebaseAuth.instance.currentUser?.displayName ?? '';

    return OrderDTO(
      customer: customer,
      id: '',
      email: email,
      mechanic: 'Not Assigned',
      status: 'pending',
      totalAmount: totalAmount ?? 0.0,
      type: type ?? 'oil changing',
      paymentMethod: paymentMethod ?? 'Credit Card',
      paymentStatus: paymentStatus ?? 'Paid',
      transactionId: transactionId ?? '',
      vehicle: vehicle ?? '',
      carName: carName ?? '',
      carModel: carModel ?? '',
      address: address ?? '',
      phone: phone ?? '',
      notes: notes ?? '',
      createdAt: DateTime.now().toIso8601String(),
      items: items ?? [],
      serviceIdDTOs:
          servicesIds
              ?.map((serviceId) => ServiceIdDTO(serviceId: serviceId))
              .toList() ??
          [],
    );
  }

  Future<void> _notifyAdminsAboutNewOrder(OrderEntity order) async {
    final adminsSnapshot = await FirebaseFirestore.instance
        .collection(RegisterUserDTO.collection)
        .where('role', isEqualTo: 'admin')
        .get();

    final adminTokens = adminsSnapshot.docs
        .map((doc) => doc.data()['fcmToken'] as String?)
        .whereType<String>()
        .where((token) => token.isNotEmpty)
        .toList();

    for (final token in adminTokens) {
      await sendNotificationRequestApi.sendNotification(
        fcmToken: token,
        title: 'New order received',
        body: 'A new order for ${order.type} is waiting for review.',
        data: {'orderId': order.id, 'type': 'new_order'},
      );
    }
  }

  Future<void> _notifyTechnicianAboutAssignment(
    OrderEntity order,
    String? mechanicEmail,
  ) async {
    if (mechanicEmail == null || mechanicEmail.isEmpty) {
      return;
    }

    final technicianDoc = await FirebaseFirestore.instance
        .collection(RegisterUserDTO.collection)
        .where('email', isEqualTo: mechanicEmail)
        .limit(1)
        .get();

    if (technicianDoc.docs.isEmpty) {
      return;
    }

    final technicianToken =
        technicianDoc.docs.first.data()['fcmToken'] as String?;
    if (technicianToken == null || technicianToken.isEmpty) {
      return;
    }

    await sendNotificationRequestApi.sendNotification(
      fcmToken: technicianToken,
      title: 'You were assigned to an order',
      body: 'You have been assigned to order ${order.id}.',
      data: {'orderId': order.id, 'type': 'order_assigned'},
    );
  }

  Future<void> _notifyCustomerAndAdminsAboutOrderUpdate(
    OrderEntity order,
  ) async {
    try {
      final customerToken = await sendNotificationRequestApi
          .getFcmTokenFromFirebase(null, email: order.email);

      if (customerToken != null && customerToken.isNotEmpty) {
        print('Sending notification to customer with token: $customerToken');
        await sendNotificationRequestApi.sendNotification(
          fcmToken: customerToken,
          title: 'Order status updated',
          body: 'Your order ${order.id} is now ${order.status}.',
          data: {'orderId': order.id, 'type': 'order_updated'},
        );
      }

      final adminsSnapshot = await FirebaseFirestore.instance
          .collection(RegisterUserDTO.collection)
          .where('role', isEqualTo: 'admin')
          .get();

      final adminTokens = adminsSnapshot.docs
          .map((doc) => doc.data()['fcmToken'] as String?)
          .whereType<String>()
          .where((token) => token.isNotEmpty)
          .toList();

      for (final token in adminTokens) {
        await sendNotificationRequestApi.sendNotification(
          fcmToken: token,
          title: 'Order status updated',
          body: 'Order ${order.id} is now ${order.status}.',
          data: {'orderId': order.id, 'type': 'order_updated'},
        );
      }
      print('Notifications sent successfully for order ${order.id}');
    } catch (e) {
      print(
        'Error in _notifyCustomerAndAdminsAboutOrderUpdate: ${e.toString()}',
      );
      throw Exception('Failed to notify customer and admins: ${e.toString()}');
    }
  }
}

// ===== Intends =====

sealed class OrderIntend {}

class UpdateOrderIntend extends OrderIntend {}

class GetAllOrdersIntend extends OrderIntend {}

class AddOrderIntend extends OrderIntend {}

class CancelOrderIntend extends OrderIntend {}

class UpdateMechanicIntend extends OrderIntend {}

class GetOrdersByCustomerIntend extends OrderIntend {}

class GetOrdersByMechanicianIntend extends OrderIntend {}

class GetPendingOrdersIntend extends OrderIntend {}

class GetOnProgressOrdersIntend extends OrderIntend {}

class GetCompletedOrdersIntend extends OrderIntend {}
