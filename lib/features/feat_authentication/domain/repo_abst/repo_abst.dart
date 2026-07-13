import 'package:motory_project/features/feat_authentication/data/dto/user_credential.dart';

abstract class LoginRepoAbst {
  Future<UID> loginRequest(String email, String password);
  Future<void> logoutRequest();
}
