sealed class RegisterStates<T> {}

class RegisterSucces<T> extends RegisterStates<T> {
  final T? data;
  RegisterSucces({this.data});
}

class RegisterError<T> extends RegisterStates<T> {
  final String message;
  RegisterError(this.message);
}
