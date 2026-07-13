import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_admin_screens/data/dto/service_dto.dart';
import 'package:motory_project/features/feat_admin_screens/data/firestore/service_firestore.dart';
import 'package:motory_project/features/feat_admin_screens/data/network/service_network.dart';
import 'package:motory_project/features/feat_admin_screens/domain/data_source/service_data_source_abst.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';

@Injectable(as: ServiceDataSourceAbst)
class ServiceDataSource implements ServiceDataSourceAbst {
  final ServiceFirestore serviceFirestore;
  ServiceDataSource({required this.serviceFirestore});

  @override
  Future<ServiceNetworkResult<ServiceEntity>> addService(ServiceDTO dto) async {
    final result = await serviceFirestore.addService(dto);
    if (result is ServiceSuccess<ServiceDTO>) {
      return ServiceSuccess<ServiceEntity>(result.data.toEntity());
    } else if (result is ServiceError<ServiceDTO>) {
      throw Exception(result.message);
    } else {
      return ServiceError<ServiceEntity>('Unknown error occurred');
    }
  }

  @override
  Future<ServiceNetworkResult<List<ServiceEntity>>> getAllServices() async {
    final result = await serviceFirestore.getAllServices();
    if (result is ServiceSuccess<List<ServiceDTO>>) {
      return ServiceSuccess<List<ServiceEntity>>(
        result.data.map((e) => e.toEntity()).toList(),
      );
    } else if (result is ServiceError<List<ServiceDTO>>) {
      throw Exception(result.message);
    } else {
      return ServiceError<List<ServiceEntity>>('Unknown error occurred');
    }
  }

  @override
  Future<ServiceNetworkResult<ServiceEntity>> updateService(
    String id,
    ServiceDTO dto,
  ) async {
    final result = await serviceFirestore.updateService(id, dto);
    if (result is ServiceSuccess<ServiceDTO>) {
      return ServiceSuccess<ServiceEntity>(result.data.toEntity());
    } else if (result is ServiceError<ServiceDTO>) {
      throw Exception(result.message);
    } else {
      return ServiceError<ServiceEntity>('Unknown error occurred');
    }
  }

  @override
  Future<ServiceNetworkResult<ServiceEntity>> deleteService(String id) async {
    final result = await serviceFirestore.deleteService(id);
    if (result is ServiceSuccess<ServiceDTO>) {
      return ServiceSuccess<ServiceEntity>(result.data.toEntity());
    } else if (result is ServiceError<ServiceDTO>) {
      throw Exception(result.message);
    } else {
      return ServiceError<ServiceEntity>('Unknown error occurred');
    }
  }
}
