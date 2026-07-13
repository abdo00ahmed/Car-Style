import 'package:motory_project/features/register_feature/data/DTO/register_dto.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';

abstract class RegisterRepositoryAbst {
  Future<RegisterUserEntity> registerUserRepo(RegisterUserDTO registerUserDTO);
  Future<List<RegisterUserEntity>> getAllUsers();
  Future<List<RegisterUserEntity>> getUsersByRole(String role);
  Future<RegisterUserEntity> updateUserRole(String id, String newRole);
}
