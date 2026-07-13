import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feature_reset_password/data/firebase/reset_password_by_link.dart';
import 'package:motory_project/features/feature_reset_password/domain/repository/reset_password_data_source_abst.dart';

@Injectable(as: ResetPasswordDataSourceAbst)
class ResetPasswordByLinkDataSource implements ResetPasswordDataSourceAbst {
  ResetPasswordByLinkDataSource(this.reset);
  ResetPasswordByLink reset;
  @override
  Future<void> sendEmailDataSource(String email) async {
    try {
      await reset.resetPassword(email);
    } on Exception catch (e) {
      throw Exception(e.toString());
    }
  }
}
