import 'package:injectable/injectable.dart';
import 'package:motory_project/features/register_feature/domain/repository/register_repository_abst.dart';

@injectable
class SendVerificationEmailUseCase {
  final RegisterRepositoryAbst _registerRepository;

  SendVerificationEmailUseCase(this._registerRepository);

  Future<bool> execute() async {
    return await _registerRepository.sendUserEmail();
  }
}
