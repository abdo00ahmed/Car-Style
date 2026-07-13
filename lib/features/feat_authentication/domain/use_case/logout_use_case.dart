import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_authentication/domain/repo_abst/repo_abst.dart';

@Injectable()
class LogoutUseCase {
  final LoginRepoAbst loginRepoAbst;

  LogoutUseCase({required this.loginRepoAbst});

  Future<void> execute() {
    return loginRepoAbst.logoutRequest();
  }
}
