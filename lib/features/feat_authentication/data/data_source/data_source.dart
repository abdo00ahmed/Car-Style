import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_authentication/data/dto/user_credential.dart';
import 'package:motory_project/features/feat_authentication/data/fire_auth/login_with_email_and_password.dart';
import 'package:motory_project/features/feat_authentication/data/network/states.dart';
import 'package:motory_project/features/feat_authentication/domain/data_source_abst/data_source_abst.dart';

@Injectable(as: LoginDataSourceAbst)
class DataSource implements LoginDataSourceAbst {
  LoginWithEmailAndPassword loginWithEmailAndPassword;
  DataSource({required this.loginWithEmailAndPassword});

  @override
  Future<UID?> loginRequest(String email, String password) async {
    final user = await loginWithEmailAndPassword.loginWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (user is Succes<UID>) {
      if (user.data != null) {
        final userCredential = user.data;
        return userCredential;
      }
    }
    if (user is Error<UID>) {
      throw Exception(user.message);
    } else {
      throw Exception('unknown login error');
    }
  }

  @override
  Future<void> logoutRequest() async {
    await loginWithEmailAndPassword.logout();
  }
}
