import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final DateTime timestamp;
  ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    required this.timestamp,
  });
  factory ChatMessage.fromDoc(doc) {
    final d = doc.data()! as Map<String, dynamic>;
    return ChatMessage(
      id: doc.id,
      senderId: d['senderId'] as String,
      text: d['text'] as String,
      timestamp: (d['timestamp'] as Timestamp).toDate(),
    );
  }
}
