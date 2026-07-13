import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_dto/order_dto.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_firestore/order_firestore.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_network/order_network.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/domain/data_source/order_data_source_abst.dart';

@Injectable(as: OrderDataSourceAbst)
class OrderDataSource implements OrderDataSourceAbst {
  OrderFirestore orderFirestore;
  OrderDataSource({required this.orderFirestore});

  @override
  Future<OrderNetworkResult<OrderEntity>> addOrder(OrderDTO orderDTO) async {
    final result = await orderFirestore.addOrder(orderDTO);
    if (result is OrderSuccess<OrderDTO>) {
      return OrderSuccess<OrderEntity>(result.data.toEntity());
    } else if (result is OrderError<OrderDTO>) {
      throw Exception(result.message);
    } else {
      return OrderError<OrderEntity>('Unknown error occurred');
    }
  }

  @override
  Future<OrderNetworkResult<OrderEntity>> cancelOrder(String id) async {
    final result = await orderFirestore.cancelOrder(id);
    if (result is OrderSuccess<OrderDTO>) {
      return OrderSuccess<OrderEntity>(result.data.toEntity());
    } else if (result is OrderError<OrderDTO>) {
      throw Exception(result.message);
    } else {
      return OrderError<OrderEntity>('Unknown error occurred');
    }
  }

  @override
  Future<OrderNetworkResult<List<OrderEntity>>> getAllOrders() async {
    final result = await orderFirestore.getAllOrders();
    if (result is OrderSuccess<List<OrderDTO>>) {
      return OrderSuccess<List<OrderEntity>>(
        result.data.map((e) => e.toEntity()).toList(),
      );
    } else if (result is OrderError<List<OrderDTO>>) {
      throw Exception(result.message);
    } else {
      return OrderError<List<OrderEntity>>('Unknown error occurred');
    }
  }

  @override
  Future<OrderNetworkResult<OrderEntity>> updateOrderStatus(
    String id,
    String newStatus,
  ) async {
    final result = await orderFirestore.updateOrderStatus(id, newStatus);
    if (result is OrderSuccess<OrderDTO>) {
      return OrderSuccess<OrderEntity>(result.data.toEntity());
    } else if (result is OrderError<OrderDTO>) {
      throw Exception(result.message);
    } else {
      return OrderError<OrderEntity>('Unknown error occurred');
    }
  }

  @override
  Future<OrderNetworkResult<OrderEntity>> updateOrderMechanic(
    String id,
    String newMechanic,
  ) async {
    final result = await orderFirestore.updateOrderMechanic(id, newMechanic);
    if (result is OrderSuccess<OrderDTO>) {
      return OrderSuccess<OrderEntity>(result.data.toEntity());
    } else if (result is OrderError<OrderDTO>) {
      throw Exception(result.message);
    } else {
      return OrderError<OrderEntity>('Unknown error occurred');
    }
  }
}
