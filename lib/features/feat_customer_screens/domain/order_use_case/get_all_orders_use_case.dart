import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_network/order_network.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/domain/repository/order_repo_abst.dart';

@injectable
class GetAllOrdersUseCase {
  final OrderRepoAbst orderRepoAbst;
  GetAllOrdersUseCase({required this.orderRepoAbst});
  Future<List<OrderEntity>> execute() async {
    final result = await orderRepoAbst.getAllOrders();
    if (result is OrderSuccess<List<OrderEntity>>) {
      return result.data;
    } else if (result is OrderError<List<OrderEntity>>) {
      throw Exception(result.message);
    } else {
      throw Exception('Unknown error occurred');
    }
  }
}
