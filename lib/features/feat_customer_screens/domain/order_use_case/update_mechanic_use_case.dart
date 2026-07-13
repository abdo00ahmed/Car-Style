import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_network/order_network.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/domain/repository/order_repo_abst.dart';

@injectable
class UpdateMechanicUseCase {
  final OrderRepoAbst orderRepoAbst;
  UpdateMechanicUseCase({required this.orderRepoAbst});
  Future<OrderEntity> execute(String id, String newMechanic) async {
    final result = await orderRepoAbst.updateOrderMechanic(id, newMechanic);
    if (result is OrderSuccess<OrderEntity>) {
      final updatedOrderMechanic = result.data;
      return updatedOrderMechanic;
    } else if (result is OrderError<OrderEntity>) {
      throw Exception(result.message);
    } else {
      throw Exception('Unknown error occurred');
    }
  }
}
