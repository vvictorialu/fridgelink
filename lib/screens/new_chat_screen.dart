import 'package:flutter/material.dart';
import '../services/user_service.dart';
import '../services/chat_service.dart';
import 'chat_screen.dart';

class NewChatScreen extends StatelessWidget {
  const NewChatScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final userSvc = UserService();
    final chatSvc = ChatService();

    return Scaffold(
      appBar: AppBar(title: const Text('Start New Chat')),
      body: StreamBuilder<List<Map<String,String>>>(
        stream: userSvc.watchOtherUsers(),
        builder: (ctx, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          //if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final users = snap.data!;
          if (users.isEmpty) {
            return const Center(child: Text('No other users found.'));
          }
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (ctx, i) {
              final u = users[i];
              final uid = u['uid']!;
              final name = u['displayName']!;
              return ListTile(
                title: Text(name),
                onTap: () async {
                  //debug log so it ran
                  debugPrint('Start chat with $uid ($name)');
                  final convId = await chatSvc.startConversation(uid);
                  debugPrint('Conversation ID: $convId');
                  Navigator.of(context).push(  //pushReplacement
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        convId: convId,
                        otherUid: name,
                      ),
                    ),
                  );
                  // ScaffoldMessenger.of(context).showSnackBar(
                  //   SnackBar(content: Text('Opening chat with $name')),
                  // );
                },
              );
            },
          );
        },
      ),
    );
  }
}
