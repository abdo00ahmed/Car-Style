import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_payment/domain/data_source/payment_data_source_abst.dart';
import 'package:motory_project/features/feat_payment/domain/entity/payment_entity.dart';
import 'package:motory_project/features/feat_payment/domain/entity/refund_entity.dart';
import 'package:motory_project/features/feat_payment/domain/entity/refund_request_entity.dart';
import 'package:motory_project/features/feat_payment/domain/repo/payment_repo_abst.dart';
import 'package:motory_project/features/feat_payment/network/payment_network.dart';

@Injectable(as: PaymentRepoAbst)
class PaymentRepo implements PaymentRepoAbst {
  PaymentDataSourceAbst _dataSource;
  PaymentRepo(this._dataSource);
  @override
  Future<PaymentNetworkResult<PaymentEntity>> createPaymentIntent({
    required String orderId,
  }) async {
    final result = await _dataSource.createPaymentIntent(orderId: orderId);
    return result;
  }

  @override
  Future<PaymentNetworkResult<RefundEntity>> getPaymentStatus({
    required String orderId,
  }) async {
    final result = await _dataSource.getPaymentStatus(orderId: orderId);
    return result;
  }

  @override
  Future<PaymentNetworkResult<RefundEntity>> refundPayment({
    required String orderId,
  }) async {
    final result = await _dataSource.refundPayment(orderId: orderId);
    return result;
  }

  @override
  Future<PaymentNetworkResult<RefundRequestEntity>> requestRefund({
    required String orderId,
  }) async {
    return _dataSource.requestRefund(orderId: orderId);
  }
}
