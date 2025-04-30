import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';

class UserService {
  final _db = FirebaseFirestore.instance;
  final _me = FirebaseAuth.instance.currentUser!.uid;

  //stream all other users in same apartment 
  Stream<List<UserProfile>> watchOtherUsers(String apartmentId) {
    return _db
      .collection('users')
      .where('apartmentId', isEqualTo: apartmentId)
      .snapshots()
      .map((snap) => snap.docs
        .where((doc) => doc.id != _me)                  // exclude own user
        .map((doc) => UserProfile.fromDoc(
          doc as DocumentSnapshot<Map<String, dynamic>>,
        ))
        .toList(),
      );
  }

  //stream own profile document as a UserProfile model
  Stream<UserProfile> watchMyProfile() {
    return _db
      .collection('users')
      .doc(_me)
      .snapshots()
      .where((snap) => snap.exists)  
      .map((snap) => UserProfile.fromDoc(
        // using the untyped DocumentSnapshot
        snap as DocumentSnapshot<Map<String, dynamic>>,
      ));
  }

  //     .withConverter<UserProfile>(
  //       fromFirestore: (snap, _) => UserProfile.fromDoc(snap),
  //       toFirestore: (profile, _) => profile.toMap(),
  //     )
  //     .snapshots()
  //     .map((snap) => snap.data()!);
  // }

  //update own profile fields in Firestore
  Future<void> updateProfile(UserProfile profile) {
    return _db
      .collection('users')
      .doc(profile.uid)
      .update(profile.toMap());
  }

  //returns the displayName (or email/UID) for the given user.
  Future<String> getDisplayName(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return uid;
    final data = doc.data()!;
    return (data['displayName'] as String?)
        ?? (data['email'] as String?)
        ?? uid;
  }
}