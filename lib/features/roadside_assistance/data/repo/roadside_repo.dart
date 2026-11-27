import 'package:injectable/injectable.dart';
import 'package:motory_project/features/roadside_assistance/domain/data_source/roadside_data_source_abst.dart';
import 'package:motory_project/features/roadside_assistance/domain/entities/roadside_response_entity.dart';
import 'package:motory_project/features/roadside_assistance/domain/repo/roadside_repo_abst.dart';
import 'package:motory_project/features/roadside_assistance/network/roadside_network.dart';

@Injectable(as: RoadsideRepoAbst)
class RoadsideRepo implements RoadsideRepoAbst {
  final RoadsideDataSourceAbst dataSource;

  RoadsideRepo(this.dataSource);

  @override
  Future<RoadsideNetworkStates<RoadsideResponseEntity>> serviceRequest({
    required String problem,
    required String vehicleType,
    required String notes,
    required String address,
  }) {
    return dataSource.serviceRequest(
      problem: problem,
      vehicleType: vehicleType,
      notes: notes,
      address: address,
    );
  }
}
