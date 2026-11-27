import 'package:motory_project/features/feat_payment/domain/entity/payment_entity.dart';
import 'package:motory_project/features/feat_payment/domain/entity/refund_request_entity.dart';

sealed class PaymentCubitStates<T> {}

class PaymentInitial<T> extends PaymentCubitStates<T> {}

class PaymentLoading<T> extends PaymentCubitStates<T> {}

class PaymentCubitSuccess<T> extends PaymentCubitStates<T> {
  final T data;
  PaymentCubitSuccess(this.data);
}

class PaymentSessionCreated extends PaymentCubitStates<PaymentEntity> {
  final String orderId;
  final PaymentEntity payment;

  PaymentSessionCreated({required this.orderId, required this.payment});
}

class PaymentSessionFailed extends PaymentCubitStates<PaymentEntity> {
  final String orderId;
  final String message;

  PaymentSessionFailed({required this.orderId, required this.message});
}

class PaymentCubitError<T> extends PaymentCubitStates<T> {
  final String message;
  PaymentCubitError(this.message);
}

class PaymentBanned<T> extends PaymentCubitStates<T> {
  final String reason;

  PaymentBanned(this.reason);
}

class PaymentCubitRefundSuccess<T> extends PaymentCubitStates<T> {
  final String message;
  PaymentCubitRefundSuccess(this.message);
}

class PaymentCubitRefundError<T> extends PaymentCubitStates<T> {
  final String message;
  PaymentCubitRefundError(this.message);
}

class PaymentCubitStatusSuccess<T> extends PaymentCubitStates<T> {
  final String message;
  PaymentCubitStatusSuccess(this.message);
}

class PaymentCubitStatusError<T> extends PaymentCubitStates<T> {
  final String message;
  PaymentCubitStatusError(this.message);
}

class RefundRequestLoading extends PaymentCubitStates<void> {
  final String orderId;

  RefundRequestLoading({required this.orderId});
}

class RefundRequestSuccess extends PaymentCubitStates<RefundRequestEntity> {
  final RefundRequestEntity request;

  RefundRequestSuccess(this.request);
}

class RefundRequestFailure extends PaymentCubitStates<void> {
  final String orderId;
  final String message;

  RefundRequestFailure({required this.orderId, required this.message});
}
