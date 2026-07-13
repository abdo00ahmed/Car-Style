import 'package:motory_project/features/feat_admin_screens/data/dto/service_dto.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';

abstract class ServiceRepoAbst {
  Future<ServiceEntity> addService(ServiceDTO dto);
  Future<List<ServiceEntity>> getAllServices();
  Future<ServiceEntity> updateService(String id, ServiceDTO dto);
  Future<ServiceEntity> deleteService(String id);
}
