import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feature_reset_password/domain/repository/reset_password_repo_abst.dart';

@injectable
class ResetPasswordUseCase {
  ResetPasswordUseCase(this._resetPasswordRepoAbst);
  ResetPasswordRepoAbst _resetPasswordRepoAbst;
  Future<void> call(String email) async {
    await _resetPasswordRepoAbst.sendEmailRepository(email);
  }
}
