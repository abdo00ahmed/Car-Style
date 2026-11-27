import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_payment/domain/entity/refund_request_entity.dart';
import 'package:motory_project/features/feat_payment/domain/repo/payment_repo_abst.dart';
import 'package:motory_project/features/feat_payment/network/payment_network.dart';

@injectable
class RefundRequestUseCase {
  final PaymentRepoAbst _paymentRepo;

  RefundRequestUseCase(this._paymentRepo);

  Future<PaymentNetworkResult<RefundRequestEntity>> execute({
    required String orderId,
  }) {
    return _paymentRepo.requestRefund(orderId: orderId);
  }
}
