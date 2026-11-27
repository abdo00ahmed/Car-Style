import 'package:injectable/injectable.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';
import 'package:motory_project/features/register_feature/domain/repository/register_repository_abst.dart';

@injectable
class GetUserByRoleUseCase {
  final RegisterRepositoryAbst registerRepository;
  GetUserByRoleUseCase(this.registerRepository);

  Future<List<RegisterUserEntity>> call(String role) async {
    final user = await registerRepository.getUsersByRole(role);
    print("mechanics:${user}");
    return user;
  }

  Stream<List<RegisterUserEntity>> watch(String role) {
    return registerRepository.watchUsersByRole(role);
  }
}
