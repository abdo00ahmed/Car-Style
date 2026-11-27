sealed class TicketNetworkResult<T> {}

class TicketSuccess<T> extends TicketNetworkResult<T> {
  final T? data;
  TicketSuccess(this.data);
}

class TicketError<T> extends TicketNetworkResult<T> {
  final String message;
  TicketError(this.message);
}
