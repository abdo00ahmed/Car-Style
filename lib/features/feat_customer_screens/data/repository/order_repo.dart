import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_dto/order_dto.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_network/order_network.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/domain/data_source/order_data_source_abst.dart';
import 'package:motory_project/features/feat_customer_screens/domain/repository/order_repo_abst.dart';

@Injectable(as: OrderRepoAbst)
class OrderRepo implements OrderRepoAbst {
  OrderDataSourceAbst orderDataSourceAbst;
  OrderRepo({required this.orderDataSourceAbst});

  @override
  Future<OrderNetworkResult<OrderEntity>> addOrder(OrderDTO orderDto) async {
    final result = await orderDataSourceAbst.addOrder(orderDto);
    if (result is OrderSuccess<OrderEntity>) {
      return OrderSuccess<OrderEntity>(result.data);
    } else if (result is OrderError<OrderEntity>) {
      throw Exception(result.message);
    } else {
      return OrderError<OrderEntity>('Unknown error occurred');
    }
  }

  @override
  Future<OrderNetworkResult<OrderEntity>> cancelOrder(String id) async {
    final result = await orderDataSourceAbst.cancelOrder(id);
    if (result is OrderSuccess<OrderEntity>) {
      return OrderSuccess<OrderEntity>(result.data);
    } else if (result is OrderError<OrderEntity>) {
      throw Exception(result.message);
    } else {
      return OrderError<OrderEntity>('Unknown error occurred');
    }
  }

  @override
  Future<OrderNetworkResult<List<OrderEntity>>> getAllOrders() async {
    final result = await orderDataSourceAbst.getAllOrders();
    if (result is OrderSuccess<List<OrderEntity>>) {
      return OrderSuccess<List<OrderEntity>>(result.data);
    } else if (result is OrderError<List<OrderEntity>>) {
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
    final result = await orderDataSourceAbst.updateOrderStatus(id, newStatus);
    if (result is OrderSuccess<OrderEntity>) {
      return OrderSuccess<OrderEntity>(result.data);
    } else if (result is OrderError<OrderEntity>) {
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
    final result = await orderDataSourceAbst.updateOrderMechanic(
      id,
      newMechanic,
    );
    if (result is OrderSuccess<OrderEntity>) {
      return OrderSuccess<OrderEntity>(result.data);
    } else if (result is OrderError<OrderEntity>) {
      throw Exception(result.message);
    } else {
      return OrderError<OrderEntity>('Unknown error occurred');
    }
  }
}
