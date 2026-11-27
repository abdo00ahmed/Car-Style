import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';

class RegisterUserDTO {
  static String collection = "users";
  String? email;
  String? phone;
  String? userName;
  String? password;
  String? id;
  String? fcmToken;
  String? banReason;
  bool? isBaned;
  bool? isVerified;
  String? role = "customer";
  RegisterUserDTO({
    this.email,
    this.id,
    this.password,
    this.userName,
    this.phone,
    this.fcmToken,
    this.banReason = '',
    this.isBaned = false,
    this.isVerified = false,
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
        banReason: json['banReason'] ?? '',
        isBaned: json['isBaned'] ?? false,
        isVerified: json['isVerified'] ?? false,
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
      "banReason": banReason,
      "isBaned": isBaned,
      "isVerified": isVerified,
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
    String? banReason,
    bool? isBaned,
    bool? isVerified,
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
      banReason: banReason ?? this.banReason,
      isBaned: isBaned ?? this.isBaned,
      isVerified: isVerified ?? this.isVerified,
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
      banReason: banReason ?? "",
      isBaned: isBaned ?? false,
      isVerified: isVerified ?? false,
      role: role ?? "customer",
    );
  }
}
