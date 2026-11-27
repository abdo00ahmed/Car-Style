import 'package:firebase_auth/firebase_auth.dart';
import 'package:motory_project/features/register_feature/data/DTO/register_dto.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';

abstract class RegisterDataSourceAbst {
  Future<RegisterUserEntity> registerUser(RegisterUserDTO registerUserDTO);
  Future<List<RegisterUserEntity>> getAllUsers();
  Future<List<RegisterUserEntity>> getUsersByRole(String role);
  Stream<List<RegisterUserEntity>> watchAllUsers();
  Stream<List<RegisterUserEntity>> watchUsersByRole(String role);
  Future<RegisterUserEntity> updateUserRole(String id, String newRole);
  Future<RegisterUserEntity> updateUserBan(String id, String banReason);
  Future<RegisterUserEntity> deleteUser(String id);
  Future<bool> sendUserEmail();
  Future<bool> confirmUserEmail();
}
