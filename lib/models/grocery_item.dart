import 'package:cloud_firestore/cloud_firestore.dart';

class GroceryItem {
  final String id;
  final String name;
  final bool completed;
  final Timestamp createdAt;

  GroceryItem({
    required this.id,
    required this.name,
    required this.completed,
    required this.createdAt,
  });

  factory GroceryItem.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GroceryItem(
      id: doc.id,
      name: data['name'] as String,
      completed: data['completed'] as bool? ?? false,
      createdAt: data['createdAt'] as Timestamp? ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'completed': completed,
        'createdAt': createdAt,
      };
}
