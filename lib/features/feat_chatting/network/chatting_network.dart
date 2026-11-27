sealed class ChattingNetworkResult<T> {}

class ChattingSuccess<T> extends ChattingNetworkResult<T> {
  final T? data;
  ChattingSuccess(this.data);
}

class ChattingError<T> extends ChattingNetworkResult<T> {
  final String message;
  ChattingError(this.message);
}
