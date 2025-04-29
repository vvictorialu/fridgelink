import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final _db = FirebaseFirestore.instance;
  final _me = FirebaseAuth.instance.currentUser!.uid;

  //stream all other users in same apartment or all users for now
  Stream<List<Map<String,String>>> watchOtherUsers() {
    return _db
      .collection('users')
      // .where('apartmentId', isEqualTo: myApartment) //once we have apartments
      .snapshots()
      .map((snap) => snap.docs
        .where((d) => d.id != _me)
        .map((d) {
          final data = d.data();
          return {
            'uid': d.id,
            'displayName': (data['displayName'] ?? data['email']) as String,
          };
        }).toList());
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
