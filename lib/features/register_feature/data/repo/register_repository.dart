import 'package:injectable/injectable.dart';
import 'package:motory_project/features/register_feature/data/DTO/register_dto.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';
import 'package:motory_project/features/register_feature/domain/repository/register_data_source_abst.dart';
import 'package:motory_project/features/register_feature/domain/repository/register_repository_abst.dart';

@Injectable(as: RegisterRepositoryAbst)
class RegisterRepository implements RegisterRepositoryAbst {
  final RegisterDataSourceAbst _dataSource;
  RegisterRepository(this._dataSource);
  @override
  Future<RegisterUserEntity> registerUserRepo(
    RegisterUserDTO registerUserDTO,
  ) async {
    final repoResult = await _dataSource.registerUser(registerUserDTO);
    return repoResult;
  }

  @override
  Future<List<RegisterUserEntity>> getAllUsers() async {
    final result = await _dataSource.getAllUsers();
    return result;
  }

  @override
  Future<List<RegisterUserEntity>> getUsersByRole(String role) async {
    final result = await _dataSource.getUsersByRole(role);
    return result;
  }

  @override
  Stream<List<RegisterUserEntity>> watchAllUsers() {
    return _dataSource.watchAllUsers();
  }

  @override
  Stream<List<RegisterUserEntity>> watchUsersByRole(String role) {
    return _dataSource.watchUsersByRole(role);
  }

  @override
  Future<RegisterUserEntity> updateUserRole(String id, String newRole) async {
    final result = await _dataSource.updateUserRole(id, newRole);
    return result;
  }

  @override
  Future<RegisterUserEntity> updateUserBan(String id, String banReason) async {
    return _dataSource.updateUserBan(id, banReason);
  }

  @override
  Future<RegisterUserEntity> deleteUser(String id) async {
    return _dataSource.deleteUser(id);
  }

  @override
  Future<bool> confirmUserEmail() {
    return _dataSource.confirmUserEmail();
  }

  @override
  Future<bool> sendUserEmail() {
    return _dataSource.sendUserEmail();
  }
}
