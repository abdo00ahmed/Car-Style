import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_admin_screens/data/dto/service_dto.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:motory_project/features/feat_admin_screens/domain/use_case/add_service_use_case.dart';
import 'package:motory_project/features/feat_admin_screens/domain/use_case/delete_service_use_case.dart';
import 'package:motory_project/features/feat_admin_screens/domain/use_case/get_all_services_use_case.dart';
import 'package:motory_project/features/feat_admin_screens/domain/use_case/update_service_use_case.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view_model/service_cubit_states.dart';

@injectable
class ServiceCubit extends Cubit<ServiceCubitStates> {
  final AddServiceUseCase addServiceUseCase;
  final GetAllServicesUseCase getAllServicesUseCase;
  final UpdateServiceUseCase updateServiceUseCase;
  final DeleteServiceUseCase deleteServiceUseCase;

  ServiceCubit(
    this.addServiceUseCase,
    this.getAllServicesUseCase,
    this.updateServiceUseCase,
    this.deleteServiceUseCase,
  ) : super(ServiceInitialState());

  List<ServiceEntity> servicesList = [];

  Future<void> intend({
    required ServiceIntend event,
    ServiceDTO? dto,
    String? id,
  }) async {
    if (event is GetAllServicesIntend) {
      emit(ServiceLoadingState());
      try {
        final result = await getAllServicesUseCase.execute();
        servicesList = result;
        emit(GetAllServicesSuccessState(services: result));
      } catch (e) {
        emit(ServiceErrorState(message: e.toString()));
      }
    } else if (event is AddServiceIntend) {
      emit(ServiceLoadingState());
      try {
        final result = await addServiceUseCase.execute(dto!);
        servicesList.add(result);
        emit(AddServiceSuccessState(service: result));
      } catch (e) {
        emit(ServiceErrorState(message: e.toString()));
      }
    } else if (event is UpdateServiceIntend) {
      emit(ServiceLoadingState());
      try {
        final result = await updateServiceUseCase.execute(id!, dto!);
        final idx = servicesList.indexWhere((s) => s.id == id);
        if (idx != -1) {
          servicesList[idx] = result;
        }
        emit(UpdateServiceSuccessState(service: result));
      } catch (e) {
        emit(ServiceErrorState(message: e.toString()));
      }
    } else if (event is DeleteServiceIntend) {
      emit(ServiceLoadingState());
      try {
        final result = await deleteServiceUseCase.execute(id!);
        servicesList.removeWhere((s) => s.id == id);
        emit(DeleteServiceSuccessState(service: result));
      } catch (e) {
        emit(ServiceErrorState(message: e.toString()));
      }
    }
  }
}

sealed class ServiceIntend {}

class GetAllServicesIntend extends ServiceIntend {}

class AddServiceIntend extends ServiceIntend {}

class UpdateServiceIntend extends ServiceIntend {}

class DeleteServiceIntend extends ServiceIntend {}
