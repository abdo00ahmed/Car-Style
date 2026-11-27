import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/roadside_assistance/domain/entities/roadside_response_entity.dart';
import 'package:motory_project/features/roadside_assistance/domain/use_cases/roadside_request_use_case.dart';
import 'package:motory_project/features/roadside_assistance/network/roadside_network.dart';
import 'package:motory_project/features/roadside_assistance/presentation/view_model/roadside_cubit_states.dart';

@injectable
class RoadsideCubit extends Cubit<RoadsideCubitStates> {
  final RoadsideRequestUseCase requestUseCase;

  RoadsideCubit(this.requestUseCase) : super(RoadsideInitial());

  Future<RoadsideNetworkStates<RoadsideResponseEntity>> request({
    required String problem,
    required String vehicleType,
    required String notes,
    required String address,
  }) async {
    emit(RoadsideLoading());

    final result = await requestUseCase.execute(
      problem: problem,
      vehicleType: vehicleType,
      notes: notes,
      address: address,
    );

    if (result is RoadsideSuccessState<RoadsideResponseEntity>) {
      emit(RoadsideSuccess(result.data));
      return result;
    } else if (result is RoadsideErrorState<RoadsideResponseEntity>) {
      emit(RoadsideError(result.error));
      return result;
    } else {
      emit(RoadsideError('Unknown error occurred.'));
      return RoadsideErrorState<RoadsideResponseEntity>(
        'Unknown error occurred.',
      );
    }
  }
}
