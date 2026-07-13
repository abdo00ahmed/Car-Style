import 'package:motory_project/features/feat_admin_screens/data/dto/service_dto.dart';
import 'package:motory_project/features/feat_admin_screens/data/network/service_network.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';

abstract class ServiceDataSourceAbst {
  Future<ServiceNetworkResult<ServiceEntity>> addService(ServiceDTO dto);
  Future<ServiceNetworkResult<List<ServiceEntity>>> getAllServices();
  Future<ServiceNetworkResult<ServiceEntity>> updateService(
    String id,
    ServiceDTO dto,
  );
  Future<ServiceNetworkResult<ServiceEntity>> deleteService(String id);
}
