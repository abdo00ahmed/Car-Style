import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feature_reset_password/domain/repository/reset_password_data_source_abst.dart';
import 'package:motory_project/features/feature_reset_password/domain/repository/reset_password_repo_abst.dart';

@Injectable(as: ResetPasswordRepoAbst)
class ResetPasswordRepoImp implements ResetPasswordRepoAbst {
  ResetPasswordRepoImp(this._resetPasswordDataSourceAbst);
  ResetPasswordDataSourceAbst _resetPasswordDataSourceAbst;
  @override
  Future<void> sendEmailRepository(String email) async {
    await _resetPasswordDataSourceAbst.sendEmailDataSource(email);
  }
}
