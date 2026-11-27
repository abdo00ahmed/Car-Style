import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/core/constant/user_roles.dart';
import 'package:motory_project/features/feat_authentication/domain/use_case/login_use_case.dart';
import 'package:motory_project/features/feat_authentication/domain/use_case/logout_use_case.dart';
import 'package:motory_project/features/feat_authentication/presentation/view_model/login_cubit_states.dart';
import 'package:motory_project/features/feat_notification/data/cloud_messaging.dart';
import 'package:motory_project/features/register_feature/domain/use_case/confirm_user_email_use_case.dart';

@injectable
class LoginCupit extends Cubit<LoginStates<String>> {
  LoginUseCase _loginUseCase;
  final CloudMessaging cloudMessaging;
  final LogoutUseCase _logoutUseCase;
  final ConfirmUserEmailUseCase _confirmUserEmailUseCase;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
  _userAccessSubscription;
  String? _currentFcmToken;

  LoginCupit(
    this._loginUseCase,
    this.cloudMessaging,
    this._logoutUseCase,
    this._confirmUserEmailUseCase,
  ) : super(LoginInitial()) {
    _watchCurrentUser();
  }

  Future<String> intend(IntendUser event, String email, String password) async {
    emit(LoginLoading<String>());
    if (event is LoginIntend) {
      try {
        final user = await _loginUseCase.execute(email, password);
        final userCredential = user.userCredential;
        if (userCredential != null) {
          if (userCredential.user?.emailVerified != true) {
            emit(
              LoginEmailVerificationRequired(
                userCredential.user?.email ?? email,
              ),
            );
            return 'email_not_verified';
          }

          print('User logged in successfully: ${userCredential.user?.uid}');
          final accessError = await _validateUserAccess(userCredential.user);
          if (accessError != null) {
            await FirebaseAuth.instance.signOut();
            emit(LoginError<String>(accessError));
            return 'banned';
          }
          await cloudMessaging.initialize();
          final role = await getRole(userCredential);
          emit(LoginSuccess<String>(data: role));
        } else {
          emit(LoginError<String>('Failed to get user role'));
        }
      } on Exception catch (e) {
        emit(LoginError<String>(e.toString()));
      }
    } else if (event is ConfirmEmailIntend) {
      final isVerified = await confirmVerifyEmailIntent();
      return isVerified ? 'email_confirmed' : 'email_not_confirmed';
    } else {
      print('Unknown intent');
      return 'unknown';
    }
    print('Unknown intent');
    return 'unknown';
  }

  Future<void> logout() async {
    emit(LoginLoading<String>());
    try {
      await cloudMessaging.clearTokenForCurrentUser();
      await _logoutUseCase.execute();
      emit(LogoutSuccess<String>());
    } on Exception catch (e) {
      emit(LoginError<String>(e.toString()));
    }
  }

  Future<String> getRole(UserCredential userCredential) async {
    final uid = userCredential.user?.uid;
    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    // Check if document exists
    if (!userDoc.exists) {
      print('User document not found in Firestore for UID: $uid');
      throw Exception('User document not found in Firestore');
    }
    print('User document found: ${userDoc.data()}');
    return UserRoles.normalize(userDoc.data()?['role']);
  }

  Future<String?> _validateUserAccess(User? user) async {
    if (user == null) return 'Unable to identify the signed-in user.';

    final data =
        (await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .get())
            .data();
    if (data == null) return 'User profile not found.';

    _currentFcmToken = await _getCurrentFcmToken();
    final storedToken = data['fcmToken'] as String? ?? '';
    final isBaned = _readBoolean(data['isBaned']);
    final banReason = data['banReason'] as String? ?? '';

    if (isBaned) {
      final reason = banReason.trim().isEmpty
          ? 'No reason was provided.'
          : banReason.trim();
      return 'Your account has been banned.\nReason: $reason';
    }

    if (storedToken.isNotEmpty &&
        _currentFcmToken != null &&
        _currentFcmToken!.isNotEmpty &&
        storedToken != _currentFcmToken) {
      return 'This account is already registered on another device.';
    }

    return null;
  }

  Future<String?> _getCurrentFcmToken() async {
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (_) {
      return null;
    }
  }

  void _watchCurrentUser() {
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      await _userAccessSubscription?.cancel();
      _userAccessSubscription = null;
      if (user == null) return;

      _currentFcmToken ??= await _getCurrentFcmToken();
      _userAccessSubscription = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots()
          .listen((snapshot) async {
            final data = snapshot.data();
            if (data == null) return;
            final isBaned = _readBoolean(data['isBaned']);
            final reason = data['banReason'] as String? ?? '';
            if (!isBaned) {
              return;
            }

            await FirebaseAuth.instance.signOut();
            emit(
              LoginBanned(
                reason.trim().isEmpty ? 'No reason was provided.' : reason,
              ),
            );
          });
    });
  }

  bool _readBoolean(Object? value) {
    if (value is bool) return value;
    return value?.toString().toLowerCase() == 'true';
  }

  @override
  Future<void> close() async {
    await _userAccessSubscription?.cancel();
    return super.close();
  }

  Future<bool> confirmVerifyEmailIntent() async {
    try {
      final isVerified = await _confirmUserEmailUseCase.execute();
      if (isVerified) {
        emit(LoginSuccess<String>(data: 'email_confirmed'));
        return true;
      } else {
        emit(LoginError<String>('Email not verified yet'));
        return false;
      }
    } on Exception catch (e) {
      emit(LoginError<String>(e.toString()));
      return false;
    }
  }
}

sealed class IntendUser {}

class LoginIntend extends IntendUser {}

class ConfirmEmailIntend extends IntendUser {}
