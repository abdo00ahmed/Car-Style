import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/core/constant/user_roles.dart';
import 'package:motory_project/features/register_feature/data/DTO/register_dto.dart';
import 'package:motory_project/features/register_feature/network/register_states.dart';
import 'package:shared_preferences/shared_preferences.dart';

@injectable
class FirebaseFirestoreDatabase {
  static CollectionReference<RegisterUserDTO> _getCollection() {
    return FirebaseFirestore.instance
        .collection(RegisterUserDTO.collection)
        .withConverter(
          fromFirestore: (snapshot, _) =>
              RegisterUserDTO.fromJson(snapshot.data()!),
          toFirestore: (user, _) => user.toJson(),
        );
  }

  static Future<void> addUser(RegisterUserDTO user) async {
    await _getCollection().doc(user.id).set(user);
  }

  static Future<RegisterUserDTO> getUserById(String uid) async {
    final userDoc = await _getCollection().doc(uid).get();
    if (!userDoc.exists) {
      throw Exception('User document not found');
    }
    return userDoc.data()!;
  }

  Future<RegisterStates<RegisterUserDTO>> createUser(
    RegisterUserDTO user,
  ) async {
    try {
      final isAdminCreatingUser = await _isCurrentUserAdmin();
      final auth = isAdminCreatingUser
          ? await _getAdminUserCreationAuth()
          : FirebaseAuth.instance;

      try {
        final credential = await auth.createUserWithEmailAndPassword(
          email: user.email ?? '',
          password: user.password ?? '',
        );
        final createdUser = credential.user;
        if (createdUser == null) {
          throw StateError('Firebase did not return the created user.');
        }

        final updatedUser = user.copyWith(id: createdUser.uid);
        if (isAdminCreatingUser) {
          await createdUser.sendEmailVerification();
        } else {
          await sendUserEmail();
        }
        await addUser(updatedUser);
        print('User created with ID: ${createdUser.uid}');
        return RegisterSucces(data: updatedUser);
      } finally {
        if (isAdminCreatingUser) await auth.signOut();
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        return RegisterError("weak-password");
      } else if (e.code == 'email-already-in-use') {
        return RegisterError("email-already-in-use");
      }
    } catch (e) {
      print(e);
      return RegisterError("An unexpected error occurred: ${e.toString()}");
    }
    return RegisterError("An unexpected error occurred");
  }

  Future<bool> _isCurrentUserAdmin() async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return false;

    final userSnapshot = await FirebaseFirestore.instance
        .collection(RegisterUserDTO.collection)
        .doc(currentUser.uid)
        .get();
    return userSnapshot.data()?['role'] == UserRoles.admin;
  }

  Future<FirebaseAuth> _getAdminUserCreationAuth() async {
    const appName = 'motory-admin-user-creation';
    FirebaseApp? secondaryApp;
    for (final app in Firebase.apps) {
      if (app.name == appName) {
        secondaryApp = app;
        break;
      }
    }

    secondaryApp ??= await Firebase.initializeApp(
      name: appName,
      options: Firebase.app().options,
    );
    return FirebaseAuth.instanceFor(app: secondaryApp);
  }

  static Future<RegisterUserDTO> updateUserSubscriptionInfoProEdition(
    String uid,
  ) async {
    print("🔍 Fetching user document for Pro update: $uid");
    final userDocRef = _getCollection().doc(uid);
    final userDoc = await userDocRef.get();
    if (!userDoc.exists) {
      print("❌ User document not found for uid: $uid");
      throw Exception('User document not found');
    }
    print("✅ User document found, updating to Pro...");
    final currentUser = userDoc.data()!;
    final updatedUser = currentUser.copyWith(
      isPro: true,
      isElite: false,
      isNormal: false,
      subscriptionEnd: DateTime.now()
          .add(Duration(days: 30))
          .millisecondsSinceEpoch,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    await userDocRef.update(updatedUser.toJson());
    print("✅ Pro subscription updated in Firestore");
    return updatedUser;
  }

  static Future<RegisterUserDTO> updateUserSubscriptionInfoEliteEdition(
    String uid,
  ) async {
    print("🔍 Fetching user document for Elite update: $uid");
    final userDocRef = _getCollection().doc(uid);
    final userDoc = await userDocRef.get();
    if (!userDoc.exists) {
      print("❌ User document not found for uid: $uid");
      throw Exception('User document not found');
    }
    print("✅ User document found, updating to Elite...");
    final currentUser = userDoc.data()!;
    final updatedUser = currentUser.copyWith(
      isPro: false,
      isElite: true,
      isNormal: false,
      subscriptionEnd: DateTime.now()
          .add(Duration(days: 30))
          .millisecondsSinceEpoch,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    await userDocRef.update(updatedUser.toJson());
    print("✅ Elite subscription updated in Firestore");
    return updatedUser;
  }

  static Future<RegisterUserDTO> updateUserSubscriptionInfoNormalEdition(
    String uid,
  ) async {
    print("🔍 Fetching user document for Normal update: $uid");
    final userDocRef = _getCollection().doc(uid);
    final userDoc = await userDocRef.get();
    if (!userDoc.exists) {
      print("❌ User document not found for uid: $uid");
      throw Exception('User document not found');
    }
    print("✅ User document found, updating to Normal...");
    final currentUser = userDoc.data()!;
    final updatedUser = currentUser.copyWith(
      isPro: false,
      isElite: false,
      isNormal: true,
      subscriptionEnd: DateTime.now()
          .add(Duration(days: 30))
          .millisecondsSinceEpoch,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    await userDocRef.update(updatedUser.toJson());
    print("✅ Normal subscription updated in Firestore");
    return updatedUser;
  }

  static Future<void> saveLastRoute(String routeName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_route', routeName);
  }

  Future<RegisterStates<List<RegisterUserDTO>>> getAllUsers() async {
    try {
      final usersSnapshot = await _getCollection().get();
      final users = usersSnapshot.docs.map((doc) => doc.data()).toList();
      return RegisterSucces(data: users);
    } on Exception catch (e) {
      return RegisterError(e.toString());
    }
  }

  Stream<List<RegisterUserDTO>> watchAllUsers() {
    return _getCollection().snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => doc.data()).toList(),
    );
  }

  Future<RegisterStates<List<RegisterUserDTO>>> getUsersByRole(
    String role,
  ) async {
    try {
      final usersSnapshot = await _getCollection()
          .where('role', isEqualTo: role)
          .get();
      final users = usersSnapshot.docs.map((doc) => doc.data()).toList();
      return RegisterSucces(data: users);
    } on Exception catch (e) {
      return RegisterError(e.toString());
    }
  }

  Stream<List<RegisterUserDTO>> watchUsersByRole(String role) {
    return _getCollection()
        .where('role', isEqualTo: role)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.data()).toList());
  }

  Future<RegisterStates<RegisterUserDTO>> updateUserRole(
    String id,
    String newRole,
  ) async {
    try {
      await _getCollection().doc(id).update({'role': newRole});

      final updatedUser = await _getCollection().doc(id).get();

      return RegisterSucces<RegisterUserDTO>(data: updatedUser.data()!);
    } on Exception catch (e) {
      return RegisterError<RegisterUserDTO>(e.toString());
    }
  }

  Future<RegisterStates<RegisterUserDTO>> updateUserBan(
    String id,
    String banReason,
  ) async {
    try {
      await _getCollection().doc(id).update({
        'banReason': banReason,
        'isBaned': banReason.trim().isNotEmpty,
      });
      final updatedUser = await _getCollection().doc(id).get();
      return RegisterSucces<RegisterUserDTO>(data: updatedUser.data()!);
    } on Exception catch (e) {
      return RegisterError<RegisterUserDTO>(e.toString());
    }
  }

  Future<RegisterStates<RegisterUserDTO>> deleteUser(String id) async {
    try {
      final user = await _getCollection().doc(id).get();
      if (!user.exists) {
        return RegisterError<RegisterUserDTO>('User document not found');
      }
      await _getCollection().doc(id).delete();
      return RegisterSucces<RegisterUserDTO>(data: user.data()!);
    } on Exception catch (e) {
      return RegisterError<RegisterUserDTO>(e.toString());
    }
  }

  Future<RegisterStates<bool>> sendUserEmail() async {
    try {
      final User? currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        return RegisterError<bool>('No signed-in user to verify');
      }
      await currentUser.sendEmailVerification();
      return RegisterSucces<bool>(data: true);
    } on FirebaseAuthException catch (e) {
      return RegisterError<bool>(e.message ?? "An error occurred");
    }
  }

  Future<RegisterStates<bool>> confirmUserEmail() async {
    try {
      final User? currentUser = FirebaseAuth.instance.currentUser;
      await currentUser?.reload();
      if (currentUser?.emailVerified ?? false) {
        await _getCollection().doc(currentUser?.uid).update({
          'isVerified': true,
        });
        return RegisterSucces<bool>(data: true);
      } else {
        return RegisterError<bool>("Email not verified yet");
      }
    } on FirebaseAuthException catch (e) {
      return RegisterError<bool>(e.message ?? "An error occurred");
    }
  }
}
