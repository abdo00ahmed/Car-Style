sealed class RoadsideNetworkStates<T> {}

class RoadsideSuccessState<T> extends RoadsideNetworkStates<T> {
  final T data;
  RoadsideSuccessState(this.data);
}

class RoadsideErrorState<T> extends RoadsideNetworkStates<T> {
  final String error;
  RoadsideErrorState(this.error);
}
