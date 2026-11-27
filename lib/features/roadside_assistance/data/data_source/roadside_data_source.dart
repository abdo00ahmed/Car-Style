import 'package:injectable/injectable.dart';
import 'package:motory_project/features/roadside_assistance/data/api/roadside_request_api.dart';
import 'package:motory_project/features/roadside_assistance/domain/data_source/roadside_data_source_abst.dart';
import 'package:motory_project/features/roadside_assistance/domain/entities/roadside_response_entity.dart';
import 'package:motory_project/features/roadside_assistance/data/DTO/roadside_response_dto.dart';
import 'package:motory_project/features/roadside_assistance/network/roadside_network.dart';

@Injectable(as: RoadsideDataSourceAbst)
class RoadsideDataSource implements RoadsideDataSourceAbst {
  final RoadsideRequestApi api;

  RoadsideDataSource(this.api);

  @override
  Future<RoadsideNetworkStates<RoadsideResponseEntity>> serviceRequest({
    required String problem,
    required String vehicleType,
    required String notes,
    required String address,
  }) async {
    final result = await api.roadsideRequest(
      problem: problem,
      vehicleType: vehicleType,
      notes: notes,
      address: address,
    );

    if (result is RoadsideSuccessState<RoadsideResponseDto>) {
      return RoadsideSuccessState<RoadsideResponseEntity>(
        result.data.toEntity(),
      );
    }

    if (result is RoadsideErrorState<RoadsideResponseDto>) {
      return RoadsideErrorState<RoadsideResponseEntity>(result.error);
    }

    return RoadsideErrorState<RoadsideResponseEntity>(
      'Unknown error occurred while requesting roadside assistance.',
    );
  }
}
