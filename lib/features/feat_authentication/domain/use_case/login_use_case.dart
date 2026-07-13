import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_authentication/data/dto/user_credential.dart';
import 'package:motory_project/features/feat_authentication/domain/repo_abst/repo_abst.dart';

@injectable
class LoginUseCase {
  final LoginRepoAbst loginRepoAbst;

  LoginUseCase({required this.loginRepoAbst});

  Future<UID> execute(String email, String password) {
    return loginRepoAbst.loginRequest(email, password);
  }
}
