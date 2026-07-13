import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_authentication/domain/use_case/login_use_case.dart';
import 'package:motory_project/features/feat_authentication/domain/use_case/logout_use_case.dart';
import 'package:motory_project/features/feat_authentication/presentation/view_model/login_cubit_states.dart';
import 'package:motory_project/features/feat_notification/data/cloud_messaging.dart';

@injectable
class LoginCupit extends Cubit<LoginStates<String>> {
  LoginUseCase _loginUseCase;
  final CloudMessaging cloudMessaging;
  final LogoutUseCase _logoutUseCase;
  LoginCupit(this._loginUseCase, this.cloudMessaging, this._logoutUseCase)
    : super(LoginInitial());

  Future<String> intend(IntendUser event, String email, String password) async {
    emit(LoginLoading<String>());
    if (event is LoginIntend) {
      try {
        final user = await _loginUseCase.execute(email, password);
        final userCredential = user.userCredential;
        if (userCredential != null) {
          print('User logged in successfully: ${userCredential.user?.uid}');
          await cloudMessaging.initialize();
          final role = await getRole(userCredential);
          emit(LoginSuccess<String>(data: role));
        } else {
          emit(LoginError<String>('Failed to get user role'));
        }
      } on Exception catch (e) {
        emit(LoginError<String>(e.toString()));
      }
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
    final role = userDoc['role'] as String?;
    if (role == 'customer') {
      return 'customer';
    } else if (role == 'admin') {
      return 'admin';
    } else if (userDoc['role'] == 'mechanic') {
      return 'mechanic';
    } else {
      return 'customer'; // Default to customer
    }
  }
}

sealed class IntendUser {}

class LoginIntend extends IntendUser {}
