class RegisterUserEntity {
  String phone;
  String email;
  String userName;
  String password;
  String id;
  String role;
  String fcmToken;
  String banReason;
  bool isBaned;
  bool isVerified;
  RegisterUserEntity({
    required this.email,
    required this.id,
    required this.password,
    required this.userName,
    required this.phone,
    this.role = "customer",
    this.fcmToken = "",
    this.banReason = "",
    this.isBaned = false,
    this.isVerified = false,
  });
}
