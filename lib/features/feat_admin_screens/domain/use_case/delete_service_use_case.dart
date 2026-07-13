import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:motory_project/features/feat_admin_screens/domain/repository/service_repo_abst.dart';

@injectable
class DeleteServiceUseCase {
  final ServiceRepoAbst repository;
  DeleteServiceUseCase({required this.repository});

  Future<ServiceEntity> execute(String id) async {
    return await repository.deleteService(id);
  }
}
