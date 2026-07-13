import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_admin_screens/data/dto/service_dto.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:motory_project/features/feat_admin_screens/domain/repository/service_repo_abst.dart';

@injectable
class AddServiceUseCase {
  final ServiceRepoAbst repository;
  AddServiceUseCase({required this.repository});

  Future<ServiceEntity> execute(ServiceDTO dto) async {
    return await repository.addService(dto);
  }
}
