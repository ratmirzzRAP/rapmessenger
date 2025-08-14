import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  final String currentUserId;
  ChatListScreen({required this.currentUserId});

  @override
  _ChatListScreenState createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final dbRef = FirebaseDatabase.instance.ref("users");
  List<Map> users = [];

  @override
  void initState() {
    super.initState();
    dbRef.onValue.listen((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data != null) {
        final temp = [];
        data.forEach((key, value) {
          if (key != widget.currentUserId) {
            temp.add({
              "id": key,
              "name": value["name"] ?? "User",
              "avatar": value["avatar"] ?? ""
            });
          }
        });
        setState(() {
          users = temp.cast<Map>();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("RAP Messenger")),
      body: ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: user["avatar"] != "" ? NetworkImage(user["avatar"]) : null,
              child: user["avatar"] == "" ? Icon(Icons.person) : null,
            ),
            title: Text(user["name"]),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(
                    currentUserId: widget.currentUserId,
                    peerId: user["id"],
                    peerName: user["name"],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}