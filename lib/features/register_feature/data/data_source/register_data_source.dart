import 'package:injectable/injectable.dart';
import 'package:motory_project/features/register_feature/data/DTO/register_dto.dart';
import 'package:motory_project/features/register_feature/data/firebase/register_firebase.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';
import 'package:motory_project/features/register_feature/domain/repository/register_data_source_abst.dart';
import 'package:motory_project/features/register_feature/network/register_states.dart';

@Injectable(as: RegisterDataSourceAbst)
class RegisterDataSource implements RegisterDataSourceAbst {
  final FirebaseFirestoreDatabase _firebaseFirestoreDatabase;
  RegisterDataSource(this._firebaseFirestoreDatabase);
  @override
  Future<RegisterUserEntity> registerUser(
    RegisterUserDTO registerUserDTO,
  ) async {
    final result = await _firebaseFirestoreDatabase.createUser(registerUserDTO);
    if (result is RegisterSucces<RegisterUserDTO>) {
      return result.data!.toEntity();
    } else if (result is RegisterError<RegisterUserDTO>) {
      throw Exception(result.message);
    } else {
      throw Exception("An unexpected error occurred");
    }
  }

  @override
  Future<List<RegisterUserEntity>> getAllUsers() async {
    final result = await _firebaseFirestoreDatabase.getAllUsers();
    if (result is RegisterSucces<List<RegisterUserDTO>>) {
      final users = result.data!.map((e) => e.toEntity()).toList();
      return users;
    } else if (result is RegisterError<List<RegisterUserDTO>>) {
      throw Exception(result.message);
    } else {
      throw Exception("An unexpected error occurred");
    }
  }

  @override
  Future<List<RegisterUserEntity>> getUsersByRole(String role) async {
    final result = await _firebaseFirestoreDatabase.getUsersByRole(role);
    if (result is RegisterSucces<List<RegisterUserDTO>>) {
      final users = result.data!.map((e) => e.toEntity()).toList();
      return users;
    } else if (result is RegisterError<List<RegisterUserDTO>>) {
      throw Exception(result.message);
    } else {
      throw Exception("An unexpected error occurred");
    }
  }

  @override
  Stream<List<RegisterUserEntity>> watchAllUsers() {
    return _firebaseFirestoreDatabase.watchAllUsers().map(
      (docs) => docs.map((dto) => dto.toEntity()).toList(),
    );
  }

  @override
  Stream<List<RegisterUserEntity>> watchUsersByRole(String role) {
    return _firebaseFirestoreDatabase
        .watchUsersByRole(role)
        .map((docs) => docs.map((dto) => dto.toEntity()).toList());
  }

  @override
  Future<RegisterUserEntity> updateUserRole(String id, String newRole) async {
    final result = await _firebaseFirestoreDatabase.updateUserRole(id, newRole);
    if (result is RegisterSucces<RegisterUserDTO>) {
      final user = result.data!;
      return user.toEntity();
    } else if (result is RegisterError<RegisterUserDTO>) {
      throw Exception("An unexpected error occurred");
    } else {
      throw Exception("An unexpected error occurred");
    }
  }

  @override
  Future<RegisterUserEntity> updateUserBan(String id, String banReason) async {
    final result = await _firebaseFirestoreDatabase.updateUserBan(
      id,
      banReason,
    );
    if (result is RegisterSucces<RegisterUserDTO>) {
      return result.data!.toEntity();
    }
    throw Exception(
      result is RegisterError<RegisterUserDTO>
          ? result.message
          : 'An unexpected error occurred',
    );
  }

  @override
  Future<RegisterUserEntity> deleteUser(String id) async {
    final result = await _firebaseFirestoreDatabase.deleteUser(id);
    if (result is RegisterSucces<RegisterUserDTO>) {
      return result.data!.toEntity();
    }
    throw Exception(
      result is RegisterError<RegisterUserDTO>
          ? result.message
          : 'An unexpected error occurred',
    );
  }

  @override
  Future<bool> confirmUserEmail() async {
    final result = await _firebaseFirestoreDatabase.confirmUserEmail();
    if (result is RegisterSucces<bool>) {
      return true;
    } else if (result is RegisterError<bool>) {
      throw Exception(result.message);
    } else {
      throw Exception("An unexpected error occurred");
    }
  }

  @override
  Future<bool> sendUserEmail() async {
    final result = await _firebaseFirestoreDatabase.sendUserEmail();
    if (result is RegisterSucces<bool>) {
      return true;
    } else if (result is RegisterError<bool>) {
      throw Exception(result.message);
    } else {
      throw Exception("An unexpected error occurred");
    }
  }
}
