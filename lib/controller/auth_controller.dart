import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Rxn<User> firebaseUser = Rxn<User>();

  @override
  void onInit() {
    super.onInit();
    // User ke auth state change ko bind kar diya
    firebaseUser.bindStream(_auth.authStateChanges());
  }

  bool get isLoggedIn => firebaseUser.value != null;

  // User ka role Firestore se fetch karne ka method
  Future<String?> getUserRole() async {
    final uid = firebaseUser.value?.uid;
    if (uid == null) return null;

    try {
      final doc = await _db.collection('users').doc(uid).get();
      return doc.data()?['role'] ?? 'user'; // default role 'user'
    } catch (e) {
      print('Error fetching user role: $e');
      return 'user';
    }
  }

  // Register karne ka method
  Future<void> register(String email, String password, String name, String role) async {
    try {
      UserCredential cred = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Firestore me user info store karo
      await _db.collection("users").doc(cred.user!.uid).set({
        "uid": cred.user!.uid,
        "email": email,
        "name": name,
        "role": role,  // yahan role pass kar raha hoon, default nahi
        "createdAt": DateTime.now().toIso8601String(),
      });
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'email-already-in-use':
          message = "This email is already registered.";
          break;
        case 'invalid-email':
          message = "The email address is not valid.";
          break;
        case 'weak-password':
          message = "The password is too weak.";
          break;
        default:
          message = "Registration failed. Please try again.";
      }
      Get.snackbar("Error", message,
          backgroundColor: Get.theme.colorScheme.error.withOpacity(0.9),
          colorText: Get.theme.colorScheme.onError);
    } catch (e) {
      Get.snackbar("Error", "Something went wrong. Please try again.");
    }
  }

  // Login karne ka method
  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);

      final uid = _auth.currentUser?.uid;
      if (uid != null) {
        final doc = await _db.collection("users").doc(uid).get();
        final role = doc.data()?['role'] ?? 'user';
        return role;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      String message;
      switch (e.code) {
        case 'user-not-found':
          message = "No user found for this email.";
          break;
        case 'wrong-password':
          message = "Incorrect password. Please try again.";
          break;
        case 'invalid-email':
          message = "The email address is not valid.";
          break;
        case 'user-disabled':
          message = "This user has been disabled.";
          break;
        default:
          message = "Login failed. Please try again.";
      }
      Get.snackbar("Error", message,
          backgroundColor: Get.theme.colorScheme.error.withOpacity(0.9),
          colorText: Get.theme.colorScheme.onError);
      return null;
    } catch (e) {
      Get.snackbar("Error", "Something went wrong. Please try again.");
      return null;
    }
  }

  // Logout ka method
  Future<void> logout() async => await _auth.signOut();
}
