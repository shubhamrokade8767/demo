import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 🔐 SIGN UP
  Future<String?> signUp(String email, String password, String role) async {
    try {
      UserCredential user = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _db.collection("users").doc(user.user!.uid).set({
        "email": email,
        "role": role,
      });

      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // 🔐 SIGN IN
  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null;
    } catch (e) {
      return e.toString();
    }
  }

  // 🔓 LOGOUT
  Future<void> signOut() async {
    await _auth.signOut();
  }
}