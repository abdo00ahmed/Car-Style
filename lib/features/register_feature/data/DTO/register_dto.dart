import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';

class RegisterUserDTO {
  static String collection = "users";
  String? email;
  String? phone;
  String? userName;
  String? password;
  String? id;
  String? fcmToken;

  String? role = "customer";
  RegisterUserDTO({
    this.email,
    this.id,
    this.password,
    this.userName,
    this.phone,
    this.fcmToken,
    this.role = "customer",
  });
  RegisterUserDTO.fromJson(Map<String, dynamic> json)
    : this(
        email: json['email'],
        phone: json['phone'],
        id: json['id'],
        password: json['password'],
        userName: json['userName'],
        fcmToken: json['fcmToken'],
        role: json['role'],
      );
  Map<String, dynamic> toJson() {
    return {
      "email": email,
      "userName": userName,
      "id": id,
      "password": password,
      "phone": phone,
      "fcmToken": fcmToken,
      "role": role,
    };
  }

  RegisterUserDTO copyWith({
    String? id,
    String? userName,
    String? email,
    String? phone,
    String? password,
    String? fcmToken,
    bool? isPro,
    bool? isElite,
    bool? isNormal,
    int? createdAt,
    int? subscriptionEnd,
    String? role,
  }) {
    return RegisterUserDTO(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      fcmToken: fcmToken ?? this.fcmToken,
      role: role ?? this.role,
    );
  }

  RegisterUserEntity toEntity() {
    return RegisterUserEntity(
      email: email ?? "",
      id: id ?? "",
      password: password ?? "",
      userName: userName ?? "",
      phone: phone ?? "",
      fcmToken: fcmToken ?? "",
      role: role ?? "customer",
    );
  }
}
