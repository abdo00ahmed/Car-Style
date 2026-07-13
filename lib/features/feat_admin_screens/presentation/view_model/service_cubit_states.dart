import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';

sealed class ServiceCubitStates {}

class ServiceInitialState extends ServiceCubitStates {}

class ServiceLoadingState extends ServiceCubitStates {}

class ServiceErrorState extends ServiceCubitStates {
  final String message;
  ServiceErrorState({required this.message});
}

class GetAllServicesSuccessState extends ServiceCubitStates {
  final List<ServiceEntity> services;
  GetAllServicesSuccessState({required this.services});
}

class AddServiceSuccessState extends ServiceCubitStates {
  final ServiceEntity service;
  AddServiceSuccessState({required this.service});
}

class UpdateServiceSuccessState extends ServiceCubitStates {
  final ServiceEntity service;
  UpdateServiceSuccessState({required this.service});
}

class DeleteServiceSuccessState extends ServiceCubitStates {
  final ServiceEntity service;
  DeleteServiceSuccessState({required this.service});
}
