import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/register_feature/data/DTO/register_dto.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';
import 'package:motory_project/features/register_feature/domain/use_case/confirm_user_email_use_case.dart';
import 'package:motory_project/features/register_feature/domain/use_case/get_all_users_use_case.dart';
import 'package:motory_project/features/register_feature/domain/use_case/get_user_by_role_use_case.dart';
import 'package:motory_project/features/register_feature/domain/use_case/register_use_case.dart';
import 'package:motory_project/features/register_feature/domain/use_case/send_verification_email_use_case.dart';
import 'package:motory_project/features/register_feature/domain/use_case/update_user_role_use_case.dart';
import 'package:motory_project/features/register_feature/domain/use_case/update_user_ban_use_case.dart';
import 'package:motory_project/features/register_feature/domain/use_case/delete_user_use_case.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit_states.dart';
import 'package:motory_project/features/feat_notification/data/api/send_notification_request_api.dart';

@injectable
class RegisterCubit extends Cubit<RegisterCubitStates> {
  final RegisterUseCase _registerUseCase;
  final GetAllUsersUseCase getAllUsersUseCase;
  final GetUserByRoleUseCase getUserByRoleUseCase;
  final UpdateUserRoleUseCase updateUserRoleUseCase;
  final UpdateUserBanUseCase updateUserBanUseCase;
  final DeleteUserUseCase deleteUserUseCase;
  final SendNotificationRequestApi sendNotificationRequestApi;
  final SendVerificationEmailUseCase sendVerificationEmailUseCase;
  RegisterCubit(
    this._registerUseCase,
    this.getAllUsersUseCase,
    this.getUserByRoleUseCase,
    this.updateUserRoleUseCase,
    this.updateUserBanUseCase,
    this.deleteUserUseCase,
    this.sendNotificationRequestApi,
    this.sendVerificationEmailUseCase,
  ) : super(RegisterCubitInitial());

  List<RegisterUserEntity> users = [];
  String currentFilter = 'All';
  Stream<List<RegisterUserEntity>>? _usersStream;
  StreamSubscription<List<RegisterUserEntity>>? _usersStreamSubscription;

  Future<void> intend(
    IntendUser event, {
    RegisterUserDTO? dto,
    String? role,
    String? id,
    String? banReason,
  }) async {
    if (event is RegisterIntend) {
      await _register(dto ?? RegisterUserDTO());
    } else if (event is UpdateRoleIntend) {
      await _updateRole(role ?? '', id ?? '');
    } else if (event is UpdateBanIntend) {
      await _updateBan(id ?? '', banReason ?? '');
    } else if (event is DeleteUserIntend) {
      await _deleteUser(id ?? '');
    } else if (event is GetAllUserIntend) {
      await changeFilter('All');
    } else if (event is GetUserByRoleIntend) {
      await changeFilter(role ?? '');
    } else if (event is SendVerificationEmailIntend) {
      await sendVerificationEmail();
    }
  }

  Future<void> changeFilter(String role) async {
    emit(RegisterCubitLoading());

    try {
      currentFilter = role;
      await _usersStreamSubscription?.cancel();
      _usersStreamSubscription = null;

      if (role == 'All') {
        _usersStream = getAllUsersUseCase.watch();
      } else {
        _usersStream = getUserByRoleUseCase.watch(role);
      }

      _usersStreamSubscription = _usersStream?.listen((updatedUsers) {
        users = updatedUsers;
        if (currentFilter == 'All') {
          emit(GetAllUsersSuccess(data: users));
        } else {
          emit(GetUsersByRoleSuccess(data: users));
        }
      });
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
      if (dto.role == 'customer') {
        await _notifyAdminsAboutNewUser(dto);
      }

      await refresh();

      emit(RegisterCubitSuccess());
    } catch (e) {
      emit(RegisterCubitError(e.toString()));
    }
  }

  Future<void> _notifyAdminsAboutNewUser(RegisterUserDTO user) async {
    try {
      await sendNotificationRequestApi.sendToUsersByRole(
        role: 'admin',
        title: 'New user registered',
        body: '${user.userName ?? 'A new user'} joined the app.',
        data: {'type': 'new_user'},
      );
    } catch (_) {}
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

  Future<void> _updateBan(String id, String banReason) async {
    emit(RegisterCubitLoading());
    try {
      await updateUserBanUseCase.call(id, banReason);
      await refresh();
      emit(
        UserActionSuccess(
          banReason.trim().isEmpty ? 'User unbanned' : 'User banned',
        ),
      );
    } catch (e) {
      emit(RegisterCubitError(e.toString()));
    }
  }

  Future<void> _deleteUser(String id) async {
    emit(RegisterCubitLoading());
    try {
      await deleteUserUseCase.call(id);
      await refresh();
      emit(UserActionSuccess('User deleted'));
    } catch (e) {
      emit(RegisterCubitError(e.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _usersStreamSubscription?.cancel();
    return super.close();
  }

  Future<bool> sendVerificationEmail() async {
    emit(RegisterCubitLoading());
    try {
      final result = await sendVerificationEmailUseCase.execute();
      emit(
        UserActionSuccess(
          result ? 'Verification email sent' : 'Failed to send email',
        ),
      );
      return result;
    } catch (e) {
      emit(RegisterCubitError(e.toString()));
      return false;
    }
  }
}

sealed class IntendUser {}

class RegisterIntend extends IntendUser {}

class UpdateRoleIntend extends IntendUser {}

class UpdateBanIntend extends IntendUser {}

class DeleteUserIntend extends IntendUser {}

class GetAllUserIntend extends IntendUser {}

class GetUserByRoleIntend extends IntendUser {}

class SendVerificationEmailIntend extends IntendUser {}
