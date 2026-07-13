import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feature_reset_password/domain/use_case/reset_password_use_case.dart';
import 'package:motory_project/features/feature_reset_password/presentation/view_model/reset_states.dart';

@injectable
class ResetCubit extends Cubit<ResetStates> {
  ResetPasswordUseCase _resetPasswordUseCase;
  ResetCubit(this._resetPasswordUseCase) : super(ResetInitial());
  Future<void> resetIntend(IntendUser intend, String email) async {
    emit(ResetLoading());
    try {
      await _resetPasswordUseCase.call(email);
      emit(ResetSuccess());
    } on Exception catch (e) {
      emit(ResetError(e.toString()));
    }
  }
}

sealed class IntendUser {}

class ResetSIntend extends IntendUser {}
