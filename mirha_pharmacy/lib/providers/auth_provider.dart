import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _databse = FirebaseFirestore.instance;

  Future<UserCredential?> registerUser({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      UserCredential registering = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return registering;
    } catch (e) {
      print("Error during register $e");
    }
  }

  Future<UserCredential?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential loggingIn = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return loggingIn; // success
    } on FirebaseAuthException catch (e) {
      // You can log or show the exact error message if needed
      print("Login error: ${e.message}");
      return null; // fail
    } catch (e) {
      print("Unexpected error: $e");
      return null; // fail
    }
  }

  // void verifyEmail(UserCredential userData) async {
  //   await userData.user!.sendEmailVerification();
  // }

  Future<void> logoutUser() async {
    await _auth.signOut();
    notifyListeners();
  }
}
