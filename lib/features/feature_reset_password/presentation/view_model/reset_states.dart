sealed class ResetStates {}

class ResetLoading extends ResetStates {}

class ResetInitial extends ResetStates {}

class ResetSuccess extends ResetStates {}

class ResetError extends ResetStates {
  String message;
  ResetError(this.message);
}
