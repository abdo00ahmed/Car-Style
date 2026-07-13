import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_admin_screens/data/dto/service_dto.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:motory_project/features/feat_admin_screens/domain/repository/service_repo_abst.dart';

@injectable
class UpdateServiceUseCase {
  final ServiceRepoAbst repository;
  UpdateServiceUseCase({required this.repository});

  Future<ServiceEntity> execute(String id, ServiceDTO dto) async {
    return await repository.updateService(id, dto);
  }
}
