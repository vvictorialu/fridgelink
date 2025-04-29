import 'package:flutter/material.dart';
import '../services/chat_service.dart';
import '../models/chat_message.dart';

class ChatScreen extends StatefulWidget {
  final String convId;
  final String otherUid; // or displayName
  const ChatScreen({ required this.convId, required this.otherUid, super.key });
  @override State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _textCtrl = TextEditingController();
  final _chatSvc  = ChatService();

  @override
  Widget build(BuildContext c) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.otherUid)),
      body: Column(
        children: [
          //message list
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: _chatSvc.watchMessages(widget.convId),
              builder: (ctx, snap) {
              //   if (snap.hasError) {
              //     return Center(child: Text('Error: ${snap.error}'));
              //   }
              //   switch (snap.connectionState) {
              //     case ConnectionState.waiting:
              //     //still waiting on first snapshot
              //     return const Center(child: CircularProgressIndicator());
              //   default:
              //     final msgs = snap.data;
              //     if (msgs == null || msgs.isEmpty) {
              //       return const Center(child: Text('No messages yet'));
              //     }
                if (!snap.hasData) return const SizedBox();
                final msgs = snap.data!;
                return ListView.builder(
                  reverse: false,
                  itemCount: msgs.length,
                  padding: const EdgeInsets.all(8),
                  itemBuilder: (_, i) { //(ctx, i) {
                    final m = msgs[i];
                    final isMine = m.senderId == _chatSvc.currentUserId;
                    return Align(
                      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isMine ? Colors.blue[200] : Colors.grey[300],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(m.text),
                      ),
                    );
                  },
                );
              }
            //},         
            ),
          ),

          //input field
          SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Type a message…',
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                    ),
                  ),
                ),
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
        ],
      ),
    );
  }
}
