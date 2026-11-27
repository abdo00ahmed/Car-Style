import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_payment/domain/entity/payment_entity.dart';
import 'package:motory_project/features/feat_payment/domain/repo/payment_repo_abst.dart';
import 'package:motory_project/features/feat_payment/network/payment_network.dart';

@injectable
class PaymentUseCase {
  PaymentRepoAbst _paymentRepo;

  PaymentUseCase(this._paymentRepo);
  Future<PaymentNetworkResult<PaymentEntity>> execute({
    required String orderId,
  }) async {
    final result = await _paymentRepo.createPaymentIntent(orderId: orderId);
    return result;
  }
}
