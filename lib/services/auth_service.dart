import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db   = FirebaseFirestore.instance;

  Future<User?> signIn(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(), password: password.trim());
    return cred.user;
  }

  Future<User?> signUp(String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(), password: password.trim());
    final user = cred.user;

    if (user != null) {
      await _db.collection('users').doc(user.uid).set({
        'email': user.email,
        'displayName': user.email,    //can prompt for a real name later
        'apartmentId': null,          //will fill in once support groups
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
      return user;  
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
