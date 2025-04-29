import 'package:flutter/material.dart';
import '../services/chat_service.dart';
import '../services/user_service.dart';
import '../models/chat_message.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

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
      appBar: AppBar(
        title: FutureBuilder<String>(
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
                  return Padding(
                      padding: EdgeInsets.only(
                        top: 4,
                        bottom: 4,
                        left: isMe ? 50 : 8,
                        right: isMe ? 8 : 50,
                      ),
                      child: Column(
                        crossAxisAlignment: isMe
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          //message bubble
                          Container(
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.7,
                            ),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isMe ? Colors.blue[200] : Colors.grey[300],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(m.text),
                          ),

                          const SizedBox(height: 4),

                          //timestamp below the bubble
                          Text(
                            DateFormat.Hm().format(m.timestamp),
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),

          //input row
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Type a message…',
                        border: OutlineInputBorder(),
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
