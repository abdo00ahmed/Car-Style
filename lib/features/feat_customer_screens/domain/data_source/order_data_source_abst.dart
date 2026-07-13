import 'package:motory_project/features/feat_customer_screens/data/order_dto/order_dto.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_network/order_network.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';

abstract class OrderDataSourceAbst {
  Future<OrderNetworkResult<List<OrderEntity>>> getAllOrders();
  Future<OrderNetworkResult<OrderEntity>> cancelOrder(String id);
  Future<OrderNetworkResult<OrderEntity>> addOrder(OrderDTO orderDto);
  Future<OrderNetworkResult<OrderEntity>> updateOrderStatus(
    String id,
    String newStatus,
  );
  Future<OrderNetworkResult<OrderEntity>> updateOrderMechanic(
    String id,
    String newMechanic,
  );
}
