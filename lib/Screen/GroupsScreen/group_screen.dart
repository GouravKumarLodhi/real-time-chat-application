import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:whatshapui/Screen/GroupsScreen/group_service.dart';


import 'group_chat_screen.dart';
import 'manage_group_members.dart';

class GroupScreen extends StatefulWidget {
  const GroupScreen({super.key});

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String currentUid = FirebaseAuth.instance.currentUser!.uid;

  final TextEditingController groupController = TextEditingController();

  final GroupService _groupService = GroupService();

  void showCreateGroupDialog() {

    showDialog(
      context: context,
      builder: (context) {

        return AlertDialog(
          title: const Text("Create New Group"),
          content: TextField(
            controller: groupController,
            decoration: const InputDecoration(
              hintText: "Enter Group Name",
            ),
          ),
          actions: [

            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),

            TextButton(
              onPressed: () async {

                if (groupController.text.isNotEmpty) {

                  await _groupService.createGroup(groupController.text);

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
        stream: _firestore
            .collection("groups")
            .where("members", arrayContains: currentUid)
            .snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          var groups = snapshot.data!.docs;

          if (groups.isEmpty) {
            return const Center(child: Text("No Groups found"));
          }

          return ListView.builder(
            itemCount: groups.length,
            itemBuilder: (context, index) {

              var group = groups[index];

              return ListTile(

                leading: const CircleAvatar(
                  backgroundColor: Color(0xff25D366),
                  child: Icon(Icons.group, color: Colors.white),
                ),

                title: Text(
                  group["name"],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),

                subtitle: Text(
                  group["lastMessage"] ?? "",
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                trailing: IconButton(
                  icon: const Icon(Icons.info_outline),
                  onPressed: () {

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ManageGroupMembers(
                          groupId: group.id,
                          groupName: group["name"],
                        ),
                      ),
                    );

                  },
                ),

                onTap: () {

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GroupChatScreen(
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
        onPressed: showCreateGroupDialog,
        backgroundColor: const Color(0xff25D366),
        child: const Icon(Icons.group_add),
      ),

    );
  }
}