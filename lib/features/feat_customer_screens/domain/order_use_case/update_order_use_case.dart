import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_network/order_network.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/domain/repository/order_repo_abst.dart';

@injectable
class UpdateOrderUseCase {
  final OrderRepoAbst orderRepoAbst;
  UpdateOrderUseCase({required this.orderRepoAbst});
  Future<OrderEntity> execute(String id, String newStatus) async {
    final result = await orderRepoAbst.updateOrderStatus(id, newStatus);
    if (result is OrderSuccess<OrderEntity>) {
      final updatedOrder = result.data;
      return updatedOrder;
    } else if (result is OrderError<OrderEntity>) {
      throw Exception(result.message);
    } else {
      throw Exception('Unknown error occurred');
    }
  }
}
