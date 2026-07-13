sealed class ServiceNetworkResult<T> {}

class ServiceSuccess<T> extends ServiceNetworkResult<T> {
  final T data;
  ServiceSuccess(this.data);
}

class ServiceError<T> extends ServiceNetworkResult<T> {
  final String message;
  ServiceError(this.message);
}
