import 'package:injectable/injectable.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';
import 'package:motory_project/features/register_feature/domain/repository/register_repository_abst.dart';

@injectable
class UpdateUserRoleUseCase {
  final RegisterRepositoryAbst registerRepository;
  UpdateUserRoleUseCase(this.registerRepository);
  Future<RegisterUserEntity> call(String id, String newRole) async {
    final user = await registerRepository.updateUserRole(id, newRole);
    return user;
  }
}
