import 'package:motory_project/features/roadside_assistance/domain/entities/roadside_response_entity.dart';

sealed class RoadsideCubitStates {}

class RoadsideInitial extends RoadsideCubitStates {}

class RoadsideLoading extends RoadsideCubitStates {}

class RoadsideSuccess extends RoadsideCubitStates {
  final RoadsideResponseEntity response;

  RoadsideSuccess(this.response);
}

class RoadsideError extends RoadsideCubitStates {
  final String message;

  RoadsideError(this.message);
}
