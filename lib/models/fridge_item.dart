import 'package:cloud_firestore/cloud_firestore.dart';

class FridgeItem {
  final String id;
  final String name;
  final DateTime expiration;
  final int quantity;
  final String category;
  final int priority; //1=high, 2=medium, 3=low

  FridgeItem({
    required this.id,
    required this.name,
    required this.expiration,
    required this.quantity,
    required this.category,
    this.priority = 2,
  });

  factory FridgeItem.fromDoc(DocumentSnapshot doc) {
    final data = doc.data()! as Map<String, dynamic>;
    return FridgeItem(
      id: doc.id,
      name: data['name'] as String,
      expiration: (data['expiration'] as Timestamp).toDate(),
      quantity: data['quantity'] as int,
      category: data['category'] as String,
      priority: data['priority'] as int? ?? 2,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'expiration': Timestamp.fromDate(expiration),
        'quantity': quantity,
        'category': category,
        'priority': priority,
      };
}
