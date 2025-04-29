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
  //creates a ChatMessage from a firestore document
  factory ChatMessage.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    //gets raw map of fields
    final data = doc.data()!;
    
    //firestore may temporarily leave `timestamp` null until the server writes it
    final rawTs = data['timestamp'];
    final ts = (rawTs is Timestamp) 
      ? rawTs.toDate() 
      : DateTime.now();

    return ChatMessage(
      id: doc.id,
      senderId: data['senderId'] as String,
      text:     data['text']     as String,
      timestamp: ts,
    );

  // factory ChatMessage.fromDoc(doc) {
  //   final d = doc.data()! as Map<String, dynamic>;
  //   final ts = data['timestamp'];
  //   return ChatMessage(
  //     id: doc.id,
  //     senderId: d['senderId'] as String,
  //     text: d['text'] as String,
  //     timestamp: ts is Timestamp
  //         ? ts.toDate()
  //         : DateTime.now(),   // fallback until serverTimestamp resolves
  //   );
  }
}
