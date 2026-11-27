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

class LoginEmailVerificationRequired extends LoginError<String> {
  final String email;

  LoginEmailVerificationRequired(this.email)
    : super('Please verify your email before logging in.');
}

class LogoutSuccess<T> extends LoginStates<T> {}

class LoginBanned<T> extends LoginStates<T> {
  final String reason;

  LoginBanned(this.reason);
}
