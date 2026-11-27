import 'package:injectable/injectable.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';
import 'package:motory_project/features/register_feature/domain/repository/register_repository_abst.dart';

@injectable
class GetAllUsersUseCase {
  final RegisterRepositoryAbst registerRepository;
  GetAllUsersUseCase(this.registerRepository);

  Future<List<RegisterUserEntity>> call() async {
    final user = await registerRepository.getAllUsers();
    return user;
  }

  Stream<List<RegisterUserEntity>> watch() {
    return registerRepository.watchAllUsers();
  }
}
