import 'package:firebase_auth/firebase_auth.dart';

class UID {
  UserCredential? userCredential;

  UID({required this.userCredential});
  UID.fromJson(UserCredential userCredentiall) {
    userCredential = userCredentiall;
  }
}
