sealed class OrderNetworkResult<T> {}

class OrderSuccess<T> extends OrderNetworkResult<T> {
  final T data;
  OrderSuccess(this.data);
}

class OrderError<T> extends OrderNetworkResult<T> {
  final String message;
  OrderError(this.message);
}
