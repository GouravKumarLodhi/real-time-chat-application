import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class GroupScreen extends StatefulWidget {
  const GroupScreen({super.key});

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String currentUid = FirebaseAuth.instance.currentUser!.uid;
  final TextEditingController groupController = TextEditingController();

  Future<void> createGroup(String name) async {
    try {
      DocumentReference groupRef = _firestore.collection("groups").doc();
      await groupRef.set({
        "name": name,
        "groupId": groupRef.id,
        "createdBy": currentUid,
        "members": [currentUid],
        "image": "",
        "createdAt": FieldValue.serverTimestamp(),
        "lastMessage": "Group Created",
        "lastMessageTime": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void showCreateGroupDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Create New Group"),
          content: TextField(
            controller: groupController,
            decoration: const InputDecoration(hintText: "Enter Group Name"),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            TextButton(
              onPressed: () async {
                if (groupController.text.isNotEmpty) {
                  await createGroup(groupController.text);
                  groupController.clear();
                  Navigator.pop(context);
                }
              },
              child: const Text("Create"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
return Scaffold(

      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection("groups").where("members", arrayContains: currentUid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text("No Groups found"));

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var group = snapshot.data!.docs[index];
              return ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0xff25D366), child: Icon(Icons.group, color: Colors.white)),
                title: Text(group["name"], style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(group["lastMessage"] ?? "", maxLines: 1, overflow: TextOverflow.ellipsis),
                trailing: IconButton(
                  icon: const Icon(Icons.info_outline, color: Color(0xff075E54)),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => ManageGroupMembers(groupId: group.id, groupName: group["name"]))),
                ),
                onTap: () {
                  // 🔹 Open Group Chat
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GroupChatScreen(
                        groupId: group.id,
                        groupName: group["name"],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff25D366),
        onPressed: showCreateGroupDialog,
        child: const Icon(Icons.group_add),
      ),
    );
  }
}

// WhatsApp Style Group Chat Screen
class GroupChatScreen extends StatefulWidget {
  final String groupId;
  final String groupName;
  const GroupChatScreen({super.key, required this.groupId, required this.groupName});

  @override
  State<GroupChatScreen> createState() => _GroupChatScreenState();
}

class _GroupChatScreenState extends State<GroupChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String currentUid = FirebaseAuth.instance.currentUser!.uid;

  void sendMessage() async {
    if (_messageController.text.trim().isEmpty) return  ;

    String msg = _messageController.text.trim();
    _messageController.clear();

    var userDoc = await _firestore.collection("users").doc(currentUid).get();
    String senderName = userDoc.get("name") ?? "Unknown";

    await _firestore.collection("groups").doc(widget.groupId).collection("messages").add({
      "senderId": currentUid,
      "senderName": senderName,
      "text": msg,
      "timestamp": FieldValue.serverTimestamp(),
    });

    await _firestore.collection("groups").doc(widget.groupId).update({
      "lastMessage": "$senderName: $msg",
      "lastMessageTime": FieldValue.serverTimestamp(),
    });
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
              stream: _firestore.collection("groups").doc(widget.groupId).collection("messages").orderBy("timestamp", descending: true).snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                var messages = snapshot.data!.docs;

                return ListView.builder(
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    var data = messages[index].data() as Map<String, dynamic>;
                    bool isMe = data["senderId"] == currentUid;
                    Timestamp? t = data["timestamp"] as Timestamp?;
                    String time = t != null ? DateFormat('hh:mm a').format(t.toDate()) : "";

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.green[100] : Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 2)],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (!isMe) Text(data["senderName"] ?? "", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueGrey, fontSize: 12)),
                            Text(data["text"] ?? ""),
                            Text(time, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(child: TextField(controller: _messageController, decoration: const InputDecoration(hintText: "Type a message...", border: InputBorder.none))),
                IconButton(icon: const Icon(Icons.send, color: Color(0xff075E54)), onPressed: sendMessage),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

//     Manage Members Screen
class ManageGroupMembers extends StatelessWidget {
  final String groupId;
  final String groupName;
  const ManageGroupMembers({super.key, required this.groupId, required this.groupName});

  @override
  Widget build(BuildContext context) {
    final FirebaseFirestore firestore = FirebaseFirestore.instance;
    return Scaffold(
      appBar: AppBar(title: Text("Manage: $groupName"), backgroundColor: const Color(0xff075E54)),
      body: StreamBuilder<DocumentSnapshot>(
        stream: firestore.collection("groups").doc(groupId).snapshots(),
        builder: (context, groupSnap) {
          if (!groupSnap.hasData || !groupSnap.data!.exists) return const Center(child: CircularProgressIndicator());
          List members = groupSnap.data!.get("members") ?? [];

          return StreamBuilder<QuerySnapshot>(
            stream: firestore.collection("users").snapshots(),
            builder: (context, userSnap) {
              if (!userSnap.hasData) return const Center(child: CircularProgressIndicator());
              return ListView.builder(
                itemCount: userSnap.data!.docs.length,
                itemBuilder: (context, index) {
                  var user = userSnap.data!.docs[index];
                  String uid = user["uid"];
                  bool isMember = members.contains(uid);
                  return ListTile(
                    title: Text(user["name"] ?? "No Name"),
                    subtitle: Text(user["email"] ?? ""),
                    trailing: ElevatedButton(
                      onPressed: () async {
                        await firestore.collection("groups").doc(groupId).update({
                          "members": isMember ? FieldValue.arrayRemove([uid]) : FieldValue.arrayUnion([uid])
                        });
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: isMember ? Colors.red : const Color(0xff25D366)),
                      child: Text(isMember ? "Remove" : "Add"),
                    ),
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
