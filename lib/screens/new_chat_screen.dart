//import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_profile.dart';
import '../services/user_service.dart';
import '../services/chat_service.dart';
import 'chat_screen.dart';

class NewChatScreen extends StatefulWidget {
  const NewChatScreen({Key? key}) : super(key: key);
  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}
class _NewChatScreenState extends State<NewChatScreen> {
  final userSvc = UserService();
  final chatSvc = ChatService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Start New Chat')),
      body: StreamBuilder<UserProfile>(
        stream: userSvc.watchMyProfile(),
        builder: (ctx, snap) {
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          //if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final me = snap.data!;
          final aptId = me.apartmentId;
          if (aptId == null || aptId.isEmpty) {
            return const Center(
              child: Text(
                'You haven’t joined an apartment yet.\n'
                'Go to Profile Settings to enter an Apartment ID.',
                textAlign: TextAlign.center,
              ),
            );
          }

          //stream all roommates in the apartment
          return StreamBuilder<List<UserProfile>>(
            stream: userSvc.watchOtherUsers(aptId),
            builder: (ctx2, snap) {
              if (snap.hasError) {
                return Center(child: Text('Error loading users: ${snap.error}'));
              }
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              //exclude own user
              final others = snap.data!
                  .where((u) => u.uid != me.uid)
                  .toList();

              if (others.isEmpty) {
                return const Center(child: Text('No other users in your apartment.'));
              }

          return ListView.builder(
            itemCount: others.length,
            itemBuilder: (ctx, i) {
              final user = others[i];
              // final uid = u['uid']!;
              // final name = u['displayName']!;
              return ListTile(
                title: Text(user.displayName),
                onTap: () async {
                  try{
                  //debug log so it ran
                  //debugPrint('Start chat with $uid ($name)');
                  final convId = await chatSvc.startConversation(user.uid);
                  if (!mounted) return;
                  //debugPrint('Conversation ID: $convId');
                  Navigator.push(  //pushReplacement
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        convId: convId,
                        otherUid: user.uid,
                      ),
                    ),
                  );
                  } catch(e){
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error starting chat: $e')),
                    );
                  }
                },
                );
                },
              );
            },
          );
        },
      ),
    );
  }
}
