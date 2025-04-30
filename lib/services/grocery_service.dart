import 'package:cloud_firestore/cloud_firestore.dart';
//import 'package:firebase_auth/firebase_auth.dart';
import '../models/grocery_item.dart';

class GroceryService {
  final _db = FirebaseFirestore.instance;
  //final _uid = FirebaseAuth.instance.currentUser!.uid;

  // CollectionReference get _col =>
  //   _db.collection('groceries').doc(_uid).collection('items');

  //stream of all items, ordered by creation time
  // Stream<List<GroceryItem>> watchItems() {
  //   return _col
  //     .orderBy('createdAt', descending: true)
  //     .snapshots()
  //     .map((snap) => snap.docs.map((d) => GroceryItem.fromDoc(d)).toList());
  // }

  //watch items for this apartment
  Stream<List<GroceryItem>> watchItems(String apartmentId) {
    return _db
      .collection('groceries')
      .doc(apartmentId)
      .collection('items')
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) =>
        snap.docs.map((d) => GroceryItem.fromDoc(d)).toList());
  }

  Future<void> addItem(String apartmentId, String name) {
    final now = Timestamp.now();
    return _db
      .collection('groceries')
      .doc(apartmentId)
      .collection('items')
      .add({
        'name': name,
        'completed': false,
        'createdAt': now,
      });
    //final now = Timestamp.now();
    // return _col.add({
    //   'name': name,
    //   'completed': false,
    //   'createdAt': now,
    // });
  }
  Future<void> toggleCompleted(String apartmentId, GroceryItem item) {
    return _db
      .collection('groceries')
      .doc(apartmentId)
      .collection('items')
      .doc(item.id)
      .update({'completed': !item.completed});
  }

  Future<void> deleteItem(String apartmentId, String id) {
    return _db
      .collection('groceries')
      .doc(apartmentId)
      .collection('items')
      .doc(id)
      .delete();
  }
}

//   Future<void> toggleCompleted(GroceryItem item) {
//     return _col.doc(item.id).update({
//       'completed': !item.completed,
//     });
//   }

//   Future<void> deleteItem(String id) {
//     return _col.doc(id).delete();
//   }
// }
