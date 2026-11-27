import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_payment/domain/entity/refund_entity.dart';
import 'package:motory_project/features/feat_payment/domain/repo/payment_repo_abst.dart';
import 'package:motory_project/features/feat_payment/network/payment_network.dart';

@injectable
class CheckStatusUseCase {
  final PaymentRepoAbst _paymentRepo;

  CheckStatusUseCase(this._paymentRepo);

  Future<PaymentNetworkResult<RefundEntity>> execute({
    required String orderId,
  }) async {
    final result = await _paymentRepo.getPaymentStatus(orderId: orderId);
    return result;
  }
}
