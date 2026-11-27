sealed class PaymentNetworkResult<T> {}

class PaymentSuccess<T> extends PaymentNetworkResult<T> {
  final T data;

  PaymentSuccess(this.data);
}

class PaymentError<T> extends PaymentNetworkResult<T> {
  final String message;

  PaymentError(this.message);
}
