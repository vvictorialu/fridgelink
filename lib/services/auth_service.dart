import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db   = FirebaseFirestore.instance;
  final _googleSignIn = GoogleSignIn();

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
        'displayName': user.email,    //can change name in profile settings
        'apartmentId': null,          //will fill in once support apt groups
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
      return user;  
  }

   Future<User?> signInWithGoogle() async {
    //google sign in dialog
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; //user aborted

    //get the authentication tokens
    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    //sign in to Firebase with Google credentials
    final userCred = await _auth.signInWithCredential(credential);
    final user     = userCred.user;
    if (user != null) {
      //make sure Firestore profile doc exists or create one
      final docRef = _db.collection('users').doc(user.uid);
      final doc    = await docRef.get();
      if (!doc.exists) {
        await docRef.set({
          'email':       user.email,
          'displayName': user.displayName ?? user.email,
          'photoURL':    user.photoURL,
          'apartmentId': null,
          'notifyGrocery': true,
          'notifyExpiry':  true,
          'notifyMessage': true,
          'defaultSort':   'Category',
          'privacy':       'Roommates',
          'createdAt':     FieldValue.serverTimestamp(),
        });
      }
    }
    return user;
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
  }
}
