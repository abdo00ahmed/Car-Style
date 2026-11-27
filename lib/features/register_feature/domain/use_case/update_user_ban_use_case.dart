import 'package:injectable/injectable.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';
import 'package:motory_project/features/register_feature/domain/repository/register_repository_abst.dart';

@injectable
class UpdateUserBanUseCase {
  final RegisterRepositoryAbst registerRepository;

  UpdateUserBanUseCase(this.registerRepository);

  Future<RegisterUserEntity> call(String id, String banReason) {
    return registerRepository.updateUserBan(id, banReason);
  }
}
