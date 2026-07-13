import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_admin_screens/data/dto/service_dto.dart';
import 'package:motory_project/features/feat_admin_screens/data/network/service_network.dart';
import 'package:motory_project/features/feat_admin_screens/domain/data_source/service_data_source_abst.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:motory_project/features/feat_admin_screens/domain/repository/service_repo_abst.dart';

@Injectable(as: ServiceRepoAbst)
class ServiceRepo implements ServiceRepoAbst {
  final ServiceDataSourceAbst serviceDataSource;

  ServiceRepo({required this.serviceDataSource});

  @override
  Future<ServiceEntity> addService(ServiceDTO dto) async {
    final result = await serviceDataSource.addService(dto);
    if (result is ServiceSuccess<ServiceEntity>) {
      return result.data;
    } else if (result is ServiceError<ServiceEntity>) {
      throw Exception(result.message);
    } else {
      throw Exception('Unknown error occurred');
    }
  }

  @override
  Future<List<ServiceEntity>> getAllServices() async {
    final result = await serviceDataSource.getAllServices();
    if (result is ServiceSuccess<List<ServiceEntity>>) {
      return result.data;
    } else if (result is ServiceError<List<ServiceEntity>>) {
      throw Exception(result.message);
    } else {
      throw Exception('Unknown error occurred');
    }
  }

  @override
  Future<ServiceEntity> updateService(String id, ServiceDTO dto) async {
    final result = await serviceDataSource.updateService(id, dto);
    if (result is ServiceSuccess<ServiceEntity>) {
      return result.data;
    } else if (result is ServiceError<ServiceEntity>) {
      throw Exception(result.message);
    } else {
      throw Exception('Unknown error occurred');
    }
  }

  @override
  Future<ServiceEntity> deleteService(String id) async {
    final result = await serviceDataSource.deleteService(id);
    if (result is ServiceSuccess<ServiceEntity>) {
      return result.data;
    } else if (result is ServiceError<ServiceEntity>) {
      throw Exception(result.message);
    } else {
      throw Exception('Unknown error occurred');
    }
  }
}
