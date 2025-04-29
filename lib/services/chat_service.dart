import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/conversation.dart';
import '../models/chat_message.dart';

class ChatService {
  final _db = FirebaseFirestore.instance;
  final _me = FirebaseAuth.instance.currentUser!.uid;

  String get currentUserId => _me;

  //watch all conversations i am in
  Stream<List<Conversation>> watchConversations() {
    return _db
      .collection('conversations')
      .where('participants', arrayContains: _me)
      .orderBy('lastUpdated', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map(Conversation.fromDoc).toList());
  }

  //make sure a conversation doc exists, then return its ID
  Future<String> startConversation(String otherUid) async {
  //build conversation id
  final ids = <String>[ _me, otherUid ]..sort();
  final convId = ids.join('_');
  final docRef = _db.collection('conversations').doc(convId);

  //see if already exist
  bool exists = false;
  try {
    final snap = await docRef.get();
    exists = snap.exists;
  } catch (e) {
    //if this throws PERMISSION_DENIED, ignore
    //the doc doesn't exist yet under firestore rules
  }

  //allow create rule
  if (!exists) {
    await docRef.set({
      'participants': ids,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }

  return convId;
}
  //watch messages in a conversation
  Stream<List<ChatMessage>> watchMessages(String convId) {
    return _db
      .collection('conversations')
      .doc(convId)
      .collection('messages')
      .orderBy('timestamp', descending: false)
      .snapshots()
      .map((snap) => snap.docs.map(ChatMessage.fromDoc).toList());
  }

  //send a message and bump the conversation timestamp
  Future<void> sendMessage(String convId, String text) async {
    final batch = _db.batch();
    final msgDoc = _db
      .collection('conversations')
      .doc(convId)
      .collection('messages')
      .doc();
    batch.set(msgDoc, {
      'senderId': _me,
      'text': text,
      'timestamp': FieldValue.serverTimestamp(),
    });
    batch.update(_db.collection('conversations').doc(convId), {
      'lastUpdated': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }
}
