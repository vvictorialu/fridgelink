import 'package:flutter/material.dart';
import '../services/chat_service.dart';
import '../services/user_service.dart';
import '../models/chat_message.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChatScreen extends StatefulWidget {
  final String convId;
  final String otherUid; // or displayName
  const ChatScreen({ required this.convId, required this.otherUid, super.key });
  @override State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _textCtrl = TextEditingController();
  final _chatSvc  = ChatService();
  final _userSvc     = UserService();
  final _scrollCtrl  = ScrollController();

  @override
  void initState() {
    super.initState();
    // Whenever new messages arrive, scroll to bottom
    _chatSvc.watchMessages(widget.convId).listen((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext c) {
    final myUid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: FutureBuilder<String>(
          future: _userSvc.getDisplayName(widget.otherUid),
          builder: (ctx, snap) {
            final name = snap.data ?? widget.otherUid;
            return Text(name);
          },
        ),
      ),
      body: Column(
        children: [
          //message list
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: _chatSvc.watchMessages(widget.convId),
              builder: (ctx, snap) {
                if (snap.hasError) {
                  return Center(child: Text('Error: ${snap.error}'));
                }
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final msgs = snap.data ?? [];
                if (msgs.isEmpty) {
                  return const Center(child: Text('No messages yet. Say hi!'));
                }
                //if (!snap.hasData) return const SizedBox();
                //final msgs = snap.data!;
                return ListView.builder(
                  controller: _scrollCtrl,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                  itemCount: msgs.length,
                  itemBuilder: (ctx, i) {
                    final m = msgs[i];
                    final isMe = m.senderId == myUid;
                  //reverse: false,
                  return FutureBuilder<String>(
                      future: _userSvc.getDisplayName(m.senderId),
                      builder: (ctx2, nameSnap) {
                        final name = (nameSnap.data != null)
                          ? nameSnap.data!
                          : (isMe ? 'You' : '…');
                    return Align(
                          alignment:
                              isMe ? Alignment.centerRight : Alignment.centerLeft,
                          child: Container(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isMe ? Colors.blue[200] : Colors.grey[300],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: isMe
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(m.text),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),

          //input field
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8, left: 8, right: 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Type a message…',
                        border: OutlineInputBorder(),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () {
                      final txt = _textCtrl.text.trim();
                      if (txt.isEmpty) return;
                      _chatSvc.sendMessage(widget.convId, txt);
                      _textCtrl.clear();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }
}
