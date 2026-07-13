sealed class LoginStates<T> {}

class LoginLoading<T> extends LoginStates<T> {}

class LoginInitial<T> extends LoginStates<T> {}

class LoginSuccess<T> extends LoginStates<T> {
  LoginSuccess({this.data});
  T? data;
}

class LoginError<T> extends LoginStates<T> {
  String message;
  LoginError(this.message);
}

class LogoutSuccess<T> extends LoginStates<T> {}
