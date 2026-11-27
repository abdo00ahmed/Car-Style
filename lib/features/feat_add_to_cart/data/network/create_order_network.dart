sealed class CreateOrderNetworkResult<T> {}

class CreateOrderSuccess<T> extends CreateOrderNetworkResult<T> {
  final T data;

  CreateOrderSuccess(this.data);
}

class CreateOrderError<T> extends CreateOrderNetworkResult<T> {
  final String message;

  CreateOrderError(this.message);
}
