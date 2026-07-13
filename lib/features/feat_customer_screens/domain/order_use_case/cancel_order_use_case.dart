import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_network/order_network.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/domain/repository/order_repo_abst.dart';

@injectable
class CancelOrderUseCase {
  final OrderRepoAbst orderRepoAbst;
  CancelOrderUseCase({required this.orderRepoAbst});
  Future<OrderEntity> execute(String id) async {
    final result = await orderRepoAbst.cancelOrder(id);
    if (result is OrderSuccess<OrderEntity>) {
      final canceldOrder = result.data;
      return canceldOrder;
    } else if (result is OrderError<OrderEntity>) {
      throw Exception(result.message);
    } else {
      throw Exception('Unknown error occurred');
    }
  }
}
