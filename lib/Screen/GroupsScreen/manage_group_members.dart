import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageGroupMembers extends StatelessWidget {

  final String groupId;
  final String groupName;

  const ManageGroupMembers({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  Widget build(BuildContext context) {

    final FirebaseFirestore firestore = FirebaseFirestore.instance;

    return Scaffold(

      appBar: AppBar(
        title: Text("Manage: $groupName"),
        backgroundColor: const Color(0xff075E54),
      ),

      body: StreamBuilder<DocumentSnapshot>(
        stream: firestore.collection("groups").doc(groupId).snapshots(),
        builder: (context, groupSnap) {

          if (!groupSnap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          List members = groupSnap.data!.get("members");

          return StreamBuilder<QuerySnapshot>(
            stream: firestore.collection("users").snapshots(),
            builder: (context, userSnap) {

              if (!userSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              return ListView.builder(
                itemCount: userSnap.data!.docs.length,
                itemBuilder: (context, index) {

                  var user = userSnap.data!.docs[index];

                  String uid = user["uid"];

                  bool isMember = members.contains(uid);

                  return ListTile(

                    title: Text(user["name"]),
                    subtitle: Text(user["email"]),

                    trailing: ElevatedButton(

                      onPressed: () async {

                        await firestore
                            .collection("groups")
                            .doc(groupId)
                            .update({

                          "members": isMember
                              ? FieldValue.arrayRemove([uid])
                              : FieldValue.arrayUnion([uid])

                        });

                      },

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