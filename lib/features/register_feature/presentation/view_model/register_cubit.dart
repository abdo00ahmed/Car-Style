import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/register_feature/data/DTO/register_dto.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';
import 'package:motory_project/features/register_feature/domain/use_case/get_all_users_use_case.dart';
import 'package:motory_project/features/register_feature/domain/use_case/get_user_by_role_use_case.dart';
import 'package:motory_project/features/register_feature/domain/use_case/register_use_case.dart';
import 'package:motory_project/features/register_feature/domain/use_case/update_user_role_use_case.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit_states.dart';

@injectable
class RegisterCubit extends Cubit<RegisterCubitStates> {
  final RegisterUseCase _registerUseCase;
  final GetAllUsersUseCase getAllUsersUseCase;
  final GetUserByRoleUseCase getUserByRoleUseCase;
  final UpdateUserRoleUseCase updateUserRoleUseCase;

  RegisterCubit(
    this._registerUseCase,
    this.getAllUsersUseCase,
    this.getUserByRoleUseCase,
    this.updateUserRoleUseCase,
  ) : super(RegisterCubitInitial());

  List<RegisterUserEntity> users = [];
  String currentFilter = 'All';

  Future<void> intend(
    IntendUser event, {
    RegisterUserDTO? dto,
    String? role,
    String? id,
  }) async {
    if (event is RegisterIntend) {
      await _register(dto ?? RegisterUserDTO());
    } else if (event is UpdateRoleIntend) {
      await _updateRole(role ?? '', id ?? '');
    } else if (event is GetAllUserIntend) {
      await changeFilter('All');
    } else if (event is GetUserByRoleIntend) {
      await changeFilter(role ?? '');
    }
  }

  Future<void> changeFilter(String role) async {
    emit(RegisterCubitLoading());

    try {
      currentFilter = role;

      if (role == 'All') {
        users = await getAllUsersUseCase.call();
        emit(GetAllUsersSuccess(data: users));
      } else {
        users = await getUserByRoleUseCase.call(role);
        emit(GetUsersByRoleSuccess(data: users));
      }
    } catch (e) {
      emit(RegisterCubitError(e.toString()));
    }
  }

  Future<void> refresh() async {
    await changeFilter(currentFilter);
  }

  Future<void> _register(RegisterUserDTO dto) async {
    emit(RegisterCubitLoading());

    try {
      await _registerUseCase.call(dto);

      await refresh();

      emit(RegisterCubitSuccess());
    } catch (e) {
      emit(RegisterCubitError(e.toString()));
    }
  }

  Future<void> _updateRole(String role, String id) async {
    emit(RegisterCubitLoading());

    try {
      final user = await updateUserRoleUseCase.call(id, role);

      await refresh();

      emit(UpdateRoleSuccess(data: user));
    } catch (e) {
      emit(RegisterCubitError(e.toString()));
    }
  }
}

sealed class IntendUser {}

class RegisterIntend extends IntendUser {}

class UpdateRoleIntend extends IntendUser {}

class GetAllUserIntend extends IntendUser {}

class GetUserByRoleIntend extends IntendUser {}
