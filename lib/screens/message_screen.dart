import 'package:flutter/material.dart';
import '../services/chat_service.dart';
import '../models/conversation.dart';
import 'chat_screen.dart';
import 'new_chat_screen.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import '../services/user_service.dart';  
import 'package:intl/intl.dart';

class MessageScreen extends StatelessWidget {
  const MessageScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final chatService = ChatService();
    final userService = UserService();    
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      //appBar: AppBar(title: const Text('')), //Messages
      body: StreamBuilder<List<Conversation>>(
        stream: chatService.watchConversations(),
        builder: (ctx, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          //if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final convos = snap.data!;
          if (convos.isEmpty) return const Center(child: Text('No conversations'));
          return ListView.builder(
            itemCount: convos.length,
            itemBuilder: (ctx, i) {
              final conv = convos[i];
              // pick the “other” participant
              final otherUid = conv.participants.firstWhere((u) => u != myUid);
              return FutureBuilder<String>(
                future: userService.getDisplayName(otherUid),
                builder: (ctx2, nameSnap) {
                  // ignore: unused_local_variable
                  final displayName = nameSnap.data ?? otherUid;
                  final timeLabel = DateFormat('MM/dd/yyyy HH:mm').format(conv.lastUpdated);
              return ListTile(
                title: Text(displayName),
                subtitle: Text('Last message: $timeLabel'),
                onTap: () => Navigator.push(ctx, MaterialPageRoute(
                  builder: (_) => ChatScreen(convId: conv.id, otherUid: otherUid),
                )),
              );
            },
          );
          },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.chat),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NewChatScreen()),
        ),
      ),
    );
  }
}
