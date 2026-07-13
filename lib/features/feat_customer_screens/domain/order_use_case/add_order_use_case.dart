import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_dto/order_dto.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_network/order_network.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/domain/repository/order_repo_abst.dart';

@injectable
class AddOrderUseCase {
  final OrderRepoAbst orderRepoAbst;
  AddOrderUseCase({required this.orderRepoAbst});
  Future<OrderEntity> execute(OrderDTO orderDto) async {
    final result = await orderRepoAbst.addOrder(orderDto);
    if (result is OrderSuccess<OrderEntity>) {
      final addedOrder = result.data;
      return addedOrder;
    } else if (result is OrderError<OrderEntity>) {
      throw Exception(result.message);
    } else {
      throw Exception('unknown Error');
    }
  }
}
