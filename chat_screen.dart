import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ChatScreen extends StatefulWidget {
  final String currentUserId;
  final String peerId;
  final String peerName;

  ChatScreen({required this.currentUserId, required this.peerId, required this.peerName});

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final dbRef = FirebaseDatabase.instance.ref("messages");
  final TextEditingController _controller = TextEditingController();
  List<Map> messages = [];

  @override
  void initState() {
    super.initState();
    final chatId = getChatId(widget.currentUserId, widget.peerId);
    dbRef.child(chatId).onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        final temp = [];
        data.forEach((key, value) {
          temp.add({
            "sender": value["sender"],
            "text": value["text"],
            "timestamp": value["timestamp"]
          });
        });
        temp.sort((a, b) => a["timestamp"].compareTo(b["timestamp"]));
        setState(() {
          messages = temp.cast<Map>();
        });
      }
    });
  }

  String getChatId(String a, String b) {
    return a.compareTo(b) > 0 ? "${a}_$b" : "${b}_$a";
  }

  void sendMessage() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    final chatId = getChatId(widget.currentUserId, widget.peerId);
    final msgRef = dbRef.child(chatId).push();
    msgRef.set({
      "sender": widget.currentUserId,
      "text": text,
      "timestamp": DateTime.now().millisecondsSinceEpoch
    });
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.peerName)),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(10),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isMe = msg["sender"] == widget.currentUserId;
                return Align(
                  alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    margin: EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.deepPurple : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      msg["text"],
                      style: TextStyle(color: isMe ? Colors.white : Colors.black),
                    ),
                  ),
                );
              },
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "Напиши сообщение...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}