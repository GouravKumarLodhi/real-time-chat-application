import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:whatshapui/Screen/GroupsScreen/group_service.dart';
import 'package:whatshapui/Screen/GroupsScreen/message_bubble.dart';



class GroupChatScreen extends StatefulWidget {

  final String groupId;
  final String groupName;

  const GroupChatScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String currentUid = FirebaseAuth.instance.currentUser!.uid;

  final TextEditingController messageController = TextEditingController();

  final GroupService groupService = GroupService();

  void sendMessage() {

    if (messageController.text.trim().isEmpty) return;

    groupService.sendGroupMessage(
      groupId: widget.groupId,
      message: messageController.text.trim(),
    );

    messageController.clear();

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: Text(widget.groupName),
        backgroundColor: const Color(0xff075E54),
        foregroundColor: Colors.white,
      ),

      body: Column(
        children: [

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore
                  .collection("groups")
                  .doc(widget.groupId)
                  .collection("messages")
                  .orderBy("timestamp", descending: true)
                  .snapshots(),
              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                var messages = snapshot.data!.docs;

                return ListView.builder(
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {

                    var data = messages[index];

                    bool isMe = data["senderId"] == currentUid;

                    Timestamp? t = data["timestamp"];

                    String time = t != null
                        ? DateFormat('hh:mm a').format(t.toDate())
                        : "";

                    return MessageBubble(
                      isMe: isMe,
                      text: data["text"],
                      senderName: data["senderName"],
                      time: time,
                    );

                  },
                );
              },
            ),
          ),

          Container(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [

                Expanded(
                  child: TextField(
                    controller: messageController,
                    decoration: const InputDecoration(
                      hintText: "Type a message...",
                      border: InputBorder.none,
                    ),
                  ),
                ),

                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: sendMessage,
                ),

              ],
            ),
          )

        ],
      ),
    );
  }
}