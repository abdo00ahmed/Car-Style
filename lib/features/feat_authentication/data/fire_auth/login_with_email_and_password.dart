import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_authentication/data/dto/user_credential.dart';
import 'package:motory_project/features/feat_authentication/data/network/states.dart';

@injectable
class LoginWithEmailAndPassword {
  Future<Result<UID>> loginWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);
      //final uid = userCredential.user?.uid;
      return Succes<UID>(data: UID.fromJson(userCredential));
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        return Error<UID>("Your password is too weak");
      } else if (e.code == 'email-already-in-use') {
        return Error<UID>("Email already in use");
      } else if (e.code == 'user-not-found') {
        return Error<UID>("User not found");
      } else if (e.code == 'wrong-password') {
        return Error<UID>("Incorrect password");
      } else if (e.code == 'invalid-email') {
        return Error<UID>("Invalid email address");
      } else if (e.code == 'user-disabled') {
        return Error<UID>("User account has been disabled");
      } else {
        return Error<UID>(e.message ?? "Authentication failed");
      }
    } catch (e) {
      return Error<UID>(e.toString());
    }
  }

  Future<Result<UID>> createAccountWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);
      final uid = userCredential;
      return Succes<UID>(data: UID.fromJson(uid));
    } catch (e) {
      return Error<UID>(e.toString());
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
  }
}
