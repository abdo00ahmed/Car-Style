import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:injectable/injectable.dart';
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
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: user.email ?? "",
            password: user.password ?? "",
          );
      final updatedUser = user.copyWith(id: credential.user?.uid);
      addUser(updatedUser);
      return RegisterSucces(data: updatedUser);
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
}
