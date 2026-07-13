import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_authentication/data/dto/user_credential.dart';
import 'package:motory_project/features/feat_authentication/domain/data_source_abst/data_source_abst.dart';
import 'package:motory_project/features/feat_authentication/domain/repo_abst/repo_abst.dart';

@Injectable(as: LoginRepoAbst)
class LoginRepo implements LoginRepoAbst {
  LoginDataSourceAbst loginDataSourceAbst;
  LoginRepo({required this.loginDataSourceAbst});

  @override
  Future<UID> loginRequest(String email, String password) async {
    final user = await loginDataSourceAbst.loginRequest(email, password);
    if (user != null) {
      return user;
    } else {
      throw Exception('unknown login error');
    }
  }

  @override
  Future<void> logoutRequest() async {
    return loginDataSourceAbst.logoutRequest();
  }
}
