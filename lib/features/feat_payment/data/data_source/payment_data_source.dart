import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_payment/data/api/check_status_api.dart';
import 'package:motory_project/features/feat_payment/data/api/create_payment_api.dart';
import 'package:motory_project/features/feat_payment/data/api/refund_api.dart';
import 'package:motory_project/features/feat_payment/data/api/refund_request_api.dart';
import 'package:motory_project/features/feat_payment/data/dto/payment_dto.dart';
import 'package:motory_project/features/feat_payment/data/dto/refund_dto.dart';
import 'package:motory_project/features/feat_payment/data/dto/refund_request_dto.dart';
import 'package:motory_project/features/feat_payment/domain/data_source/payment_data_source_abst.dart';
import 'package:motory_project/features/feat_payment/domain/entity/payment_entity.dart';
import 'package:motory_project/features/feat_payment/domain/entity/refund_entity.dart';
import 'package:motory_project/features/feat_payment/domain/entity/refund_request_entity.dart';
import 'package:motory_project/features/feat_payment/network/payment_network.dart';

@Injectable(as: PaymentDataSourceAbst)
class PaymentDataSource implements PaymentDataSourceAbst {
  CreatePaymentApi createPaymentApi;
  RefundApi refundApi;
  RefundRequestApi refundRequestApi;
  CheckStatusApi checkStatusApi;
  PaymentDataSource({
    required this.createPaymentApi,
    required this.refundApi,
    required this.refundRequestApi,
    required this.checkStatusApi,
  });
  @override
  Future<PaymentNetworkResult<PaymentEntity>> createPaymentIntent({
    required String orderId,
  }) async {
    final response = await createPaymentApi.createPayment(orderId: orderId);
    if (response is PaymentSuccess<PaymentDto>) {
      final responseEntity = response.data.toEntity();
      return PaymentSuccess<PaymentEntity>(responseEntity);
    } else if (response is PaymentError<PaymentDto>) {
      return PaymentError<PaymentEntity>(response.message);
    } else {
      return PaymentError<PaymentEntity>(
        'Unknown error occurred while creating payment intent.',
      );
    }
  }

  @override
  Future<PaymentNetworkResult<RefundEntity>> getPaymentStatus({
    required String orderId,
  }) {
    final response = checkStatusApi.checkPaymentStatus(orderId: orderId);
    return response.then((result) {
      if (result is PaymentSuccess<RefundDto>) {
        final responseEntity = result.data.toEntity();
        return PaymentSuccess<RefundEntity>(responseEntity);
      } else if (result is PaymentError<RefundDto>) {
        return PaymentError<RefundEntity>(result.message);
      } else {
        return PaymentError<RefundEntity>(
          'Unknown error occurred while checking payment status.',
        );
      }
    });
  }

  @override
  Future<PaymentNetworkResult<RefundEntity>> refundPayment({
    required String orderId,
  }) {
    final response = refundApi.refundPayment(orderId: orderId);
    return response.then((result) {
      if (result is PaymentSuccess<RefundDto>) {
        final responseEntity = result.data.toEntity();
        return PaymentSuccess<RefundEntity>(responseEntity);
      } else if (result is PaymentError<RefundDto>) {
        return PaymentError<RefundEntity>(result.message);
      } else {
        return PaymentError<RefundEntity>(
          'Unknown error occurred while processing refund.',
        );
      }
    });
  }

  @override
  Future<PaymentNetworkResult<RefundRequestEntity>> requestRefund({
    required String orderId,
  }) async {
    final result = await refundRequestApi.refundRequest(orderId: orderId);
    if (result is PaymentSuccess<RefundRequestDto>) {
      return PaymentSuccess<RefundRequestEntity>(result.data.toEntity());
    } else if (result is PaymentError<RefundRequestDto>) {
      return PaymentError<RefundRequestEntity>(result.message);
    }
    return PaymentError<RefundRequestEntity>(
      'Unknown error occurred while submitting refund request.',
    );
  }
}
