import 'package:injectable/injectable.dart';
import 'package:motory_project/features/roadside_assistance/domain/entities/roadside_response_entity.dart';
import 'package:motory_project/features/roadside_assistance/domain/repo/roadside_repo_abst.dart';
import 'package:motory_project/features/roadside_assistance/network/roadside_network.dart';

@injectable
class RoadsideRequestUseCase {
  final RoadsideRepoAbst repository;

  RoadsideRequestUseCase(this.repository);

  Future<RoadsideNetworkStates<RoadsideResponseEntity>> execute({
    required String problem,
    required String vehicleType,
    required String notes,
    required String address,
  }) {
    return repository.serviceRequest(
      problem: problem,
      vehicleType: vehicleType,
      notes: notes,
      address: address,
    );
  }
}
