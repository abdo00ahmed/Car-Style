import 'package:injectable/injectable.dart';
import 'package:motory_project/features/register_feature/domain/repository/register_repository_abst.dart';

@injectable
class ConfirmUserEmailUseCase {
  final RegisterRepositoryAbst _registerRepository;

  ConfirmUserEmailUseCase(this._registerRepository);

  Future<bool> execute() async {
    return await _registerRepository.confirmUserEmail();
  }
}
