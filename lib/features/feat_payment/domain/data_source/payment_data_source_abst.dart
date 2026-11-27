import 'package:motory_project/features/feat_payment/domain/entity/payment_entity.dart';
import 'package:motory_project/features/feat_payment/domain/entity/refund_entity.dart';
import 'package:motory_project/features/feat_payment/domain/entity/refund_request_entity.dart';
import 'package:motory_project/features/feat_payment/network/payment_network.dart';

abstract class PaymentDataSourceAbst {
  Future<PaymentNetworkResult<RefundEntity>> getPaymentStatus({
    required String orderId,
  });
  Future<PaymentNetworkResult<PaymentEntity>> createPaymentIntent({
    required String orderId,
  });
  Future<PaymentNetworkResult<RefundEntity>> refundPayment({
    required String orderId,
  });
  Future<PaymentNetworkResult<RefundRequestEntity>> requestRefund({
    required String orderId,
  });
}
