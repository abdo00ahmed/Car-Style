import 'dart:core';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_dto/order_dto.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_network/order_network.dart';

@injectable
class OrderFirestore {
  static const String collection = 'orders';

  CollectionReference<OrderDTO> getCollection() {
    return FirebaseFirestore.instance
        .collection(collection)
        .withConverter(
          fromFirestore: (snapshot, _) => OrderDTO.fromJson(snapshot.data()!),
          toFirestore: (orderDTO, _) => orderDTO.toJson(),
        );
  }

  Future<OrderNetworkResult<OrderDTO>> addOrder(OrderDTO orderDTO) async {
    try {
      // Firestore يولد Document ID
      final docRef = getCollection().doc();

      // نحط الـ ID جوه الـ DTO
      final order = orderDTO.copyWith(id: docRef.id);

      // نحفظ الـ Order
      await docRef.set(order);

      return OrderSuccess<OrderDTO>(order);
    } on Exception catch (e) {
      return OrderError<OrderDTO>(e.toString());
    }
  }

  Future<OrderNetworkResult<List<OrderDTO>>> getAllOrders() async {
    try {
      final orderDoc = await getCollection().get();

      final orders = orderDoc.docs.map((doc) => doc.data()).toList();

      return OrderSuccess<List<OrderDTO>>(orders);
    } on Exception catch (e) {
      return OrderError<List<OrderDTO>>(e.toString());
    }
  }

  Future<OrderNetworkResult<OrderDTO>> cancelOrder(String id) async {
    try {
      final orderDoc = await getCollection().doc(id).get();

      await getCollection().doc(id).delete();

      return OrderSuccess<OrderDTO>(orderDoc.data()!);
    } on Exception catch (e) {
      return OrderError<OrderDTO>(e.toString());
    }
  }

  Future<OrderNetworkResult<OrderDTO>> updateOrderStatus(
    String id,
    String newStatus,
  ) async {
    try {
      await getCollection().doc(id).update({'status': newStatus});

      final updatedOrder = await getCollection().doc(id).get();

      return OrderSuccess<OrderDTO>(updatedOrder.data()!);
    } on Exception catch (e) {
      return OrderError<OrderDTO>(e.toString());
    }
  }

  Future<OrderNetworkResult<OrderDTO>> updateOrderMechanic(
    String id,
    String newMechanic,
  ) async {
    try {
      await getCollection().doc(id).update({'mechanic': newMechanic});

      final updatedOrder = await getCollection().doc(id).get();

      return OrderSuccess<OrderDTO>(updatedOrder.data()!);
    } on Exception catch (e) {
      return OrderError<OrderDTO>(e.toString());
    }
  }
}
