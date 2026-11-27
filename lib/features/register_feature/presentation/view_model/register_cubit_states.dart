import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';

sealed class RegisterCubitStates {}

class RegisterCubitLoading extends RegisterCubitStates {}

class RegisterCubitInitial extends RegisterCubitStates {}

class RegisterCubitSuccess extends RegisterCubitStates {
  RegisterCubitSuccess({this.data});
  RegisterUserEntity? data;
}

class UpdateRoleSuccess extends RegisterCubitStates {
  UpdateRoleSuccess({this.data});
  RegisterUserEntity? data;
}

class UserActionSuccess extends RegisterCubitStates {
  final String message;

  UserActionSuccess(this.message);
}

class GetAllUsersSuccess extends RegisterCubitStates {
  GetAllUsersSuccess({this.data});
  List<RegisterUserEntity>? data;
}

class GetUsersByRoleSuccess extends RegisterCubitStates {
  GetUsersByRoleSuccess({this.data});
  List<RegisterUserEntity>? data;
}

class RegisterCubitError extends RegisterCubitStates {
  String message;
  RegisterCubitError(this.message);
}
