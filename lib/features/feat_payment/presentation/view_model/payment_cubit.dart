import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_payment/domain/entity/payment_entity.dart';
import 'package:motory_project/features/feat_payment/domain/entity/refund_entity.dart';
import 'package:motory_project/features/feat_payment/domain/entity/refund_request_entity.dart';
import 'package:motory_project/features/feat_payment/domain/use%20cases/check_status_use_case.dart';
import 'package:motory_project/features/feat_payment/domain/use%20cases/payment_use_case.dart';
import 'package:motory_project/features/feat_payment/domain/use%20cases/refund_request_use_case.dart';
import 'package:motory_project/features/feat_payment/domain/use%20cases/refund_use_case.dart';
import 'package:motory_project/features/feat_payment/network/payment_network.dart';
import 'package:motory_project/features/feat_payment/presentation/view_model/payment_cubit_states.dart';

@injectable
class PaymentCubit extends Cubit<PaymentCubitStates> {
  CheckStatusUseCase checkStatusUseCase;
  PaymentUseCase paymentUseCase;
  RefundUseCase refundUseCase;
  RefundRequestUseCase refundRequestUseCase;
  PaymentCubit(
    this.checkStatusUseCase,
    this.paymentUseCase,
    this.refundUseCase,
    this.refundRequestUseCase,
  ) : super(PaymentInitial());

  Future<void> intent({
    required PaymentIntentCubitStates intent,
    required String orderId,
  }) async {
    switch (intent) {
      case PaymentIntent():
        await paymentIntent(orderId: orderId);
        break;
      case RefundIntent():
        await refundIntent(orderId: orderId);
        break;
      case CheckStatusIntent():
        await checkStatusIntent(orderId: orderId);
        break;
      case RefundRequestIntent():
        await refundRequestIntent(orderId: orderId);
        break;
    }
  }

  Future<PaymentNetworkResult<RefundEntity>> checkStatusIntent({
    required String orderId,
  }) async {
    emit(PaymentLoading());
    final result = await checkStatusUseCase.execute(orderId: orderId);
    if (result is PaymentSuccess<RefundEntity>) {
      final data = result.data;
      emit(PaymentCubitSuccess(data));
      return result;
    } else if (result is PaymentError<RefundEntity>) {
      emit(PaymentCubitError(result.message));
      print('PaymentCubitError: ${result.message}');
      return result;
    } else {
      emit(PaymentCubitError('Unknown error'));
      print('PaymentCubitError: Unknown error');
      return PaymentError('Unknown error');
    }
  }

  Future<PaymentNetworkResult<PaymentEntity>> paymentIntent({
    required String orderId,
  }) async {
    emit(PaymentLoading());
    late final PaymentNetworkResult<PaymentEntity> result;
    try {
      result = await paymentUseCase.execute(orderId: orderId);
    } catch (error) {
      final message = error.toString();
      emit(PaymentSessionFailed(orderId: orderId, message: message));
      return PaymentError<PaymentEntity>(message);
    }

    if (result is PaymentSuccess<PaymentEntity>) {
      final data = result.data;
      emit(PaymentSessionCreated(orderId: orderId, payment: data));
      return result;
    } else if (result is PaymentError<PaymentEntity>) {
      emit(PaymentSessionFailed(orderId: orderId, message: result.message));
      return result;
    } else {
      emit(PaymentSessionFailed(orderId: orderId, message: 'Unknown error'));
      return PaymentError('Unknown error');
    }
  }

  Future<PaymentNetworkResult<RefundEntity>> refundIntent({
    required String orderId,
  }) async {
    emit(PaymentLoading());
    final result = await refundUseCase.execute(orderId: orderId);
    if (result is PaymentSuccess<RefundEntity>) {
      final data = result.data;
      emit(PaymentCubitSuccess(data));
      return result;
    } else if (result is PaymentError<RefundEntity>) {
      emit(PaymentCubitError(result.message));
      return result;
    } else {
      emit(PaymentCubitError('Unknown error'));
      return PaymentError('Unknown error');
    }
  }

  Future<void> refundRequestIntent({required String orderId}) async {
    emit(RefundRequestLoading(orderId: orderId));
    try {
      final result = await refundRequestUseCase.execute(orderId: orderId);
      if (result is PaymentSuccess<RefundRequestEntity>) {
        emit(RefundRequestSuccess(result.data));
      } else if (result is PaymentError<RefundRequestEntity>) {
        emit(RefundRequestFailure(orderId: orderId, message: result.message));
      } else {
        emit(
          RefundRequestFailure(
            orderId: orderId,
            message: 'Unknown error while submitting refund request.',
          ),
        );
      }
    } catch (error) {
      emit(
        RefundRequestFailure(
          orderId: orderId,
          message: 'Refund request failed: $error',
        ),
      );
    }
  }
}

sealed class PaymentIntentCubitStates {}

class PaymentIntent extends PaymentIntentCubitStates {}

class RefundIntent extends PaymentIntentCubitStates {}

class CheckStatusIntent extends PaymentIntentCubitStates {}

class RefundRequestIntent extends PaymentIntentCubitStates {}
