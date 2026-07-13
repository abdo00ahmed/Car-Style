import 'package:injectable/injectable.dart';
import 'package:motory_project/features/register_feature/data/DTO/register_dto.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';
import 'package:motory_project/features/register_feature/domain/repository/register_repository_abst.dart';

@injectable
class RegisterUseCase {
  final RegisterRepositoryAbst registerRepository;
  RegisterUseCase(this.registerRepository);
  Future<RegisterUserEntity> call(RegisterUserDTO registerUserDTO) async {
    try {
      final result = await registerRepository.registerUserRepo(registerUserDTO);
      return result;
    } catch (e) {
      throw Exception("Failed to register user: ${e.toString()}");
    }
  }
}
