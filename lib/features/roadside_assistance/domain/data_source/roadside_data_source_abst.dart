import 'package:motory_project/features/roadside_assistance/domain/entities/roadside_response_entity.dart';
import 'package:motory_project/features/roadside_assistance/network/roadside_network.dart';

abstract class RoadsideDataSourceAbst {
  Future<RoadsideNetworkStates<RoadsideResponseEntity>> serviceRequest({
    required String problem,
    required String vehicleType,
    required String notes,
    required String address,
  });
}
