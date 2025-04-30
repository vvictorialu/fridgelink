import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/fridge_item.dart';

class FridgeService {
  final _db = FirebaseFirestore.instance;
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  CollectionReference get _itemsRef =>
      _db.collection('fridges').doc(uid).collection('items');

  Stream<List<FridgeItem>> watchMyItems(String uid) =>
    _db
      .collection('fridges')
      .doc(uid)
      .collection('items')
      .snapshots()
      .map((snap) => snap.docs.map(FridgeItem.fromDoc).toList());
  
  Stream<List<FridgeItem>> watchFridge(String uid) =>
    watchMyItems(uid);

  // Stream<List<FridgeItem>> watchItems() {
  //   return _itemsRef.snapshots().map((snap) =>
  //       snap.docs.map((d) => FridgeItem.fromDoc(d)).toList());
  // }

  Future<void> deleteItem(String uid, String itemId) =>
    _db
      .collection('fridges')
      .doc(uid)
      .collection('items')
      .doc(itemId)
      .delete();

  Future addItem(FridgeItem item) =>
      _itemsRef.add(item.toMap());

  Future updateItem(FridgeItem item) =>
      _itemsRef.doc(item.id).update(item.toMap());

  //Future deleteItem(String id) => _itemsRef.doc(id).delete();
}
