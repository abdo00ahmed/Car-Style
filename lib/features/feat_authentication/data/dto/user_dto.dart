import 'package:firebase_auth/firebase_auth.dart';
import 'package:motory_project/features/feat_authentication/domain/entity/user_entity.dart';

class UserDTO {
  final String? id;
  final String? name;
  final String? email;
  final String? password;

  UserDTO({this.id, this.name, this.email, this.password});

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email, 'password': password};
  }

  UserDTO.fromJson(UserCredential user)
    : this(
        id: user.user?.uid ?? "",
        name: user.user?.displayName ?? "",
        email: user.user?.email ?? "",
      );
  UserEntity toEntity() {
    return UserEntity(
      email: email ?? "",
      id: id ?? "",
      name: name ?? "",
      password: password ?? "",
    );
  }
}
