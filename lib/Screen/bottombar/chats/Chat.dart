// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:whatshapui/Screen/bottombar/chats/chatdetils.dart';
//
// class Chat extends StatefulWidget {
//   const Chat({super.key});
//
//   @override
//   State<Chat> createState() => _ChatState();
// }
//
// class _ChatState extends State<Chat> {
//   final TextEditingController searchController = TextEditingController();
//   final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Column(
//         children: [
//           // WhatsApp Style Search Bar
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 15),
//               decoration: BoxDecoration(
//                 color: Colors.grey.shade200,
//                 borderRadius: BorderRadius.circular(25),
//               ),
//               child: TextField(
//                 controller: searchController,
//                 onChanged: (value) => setState(() {}),
//                 decoration: const InputDecoration(
//                   icon: Icon(Icons.search),
//                   hintText: "Search users...",
//                   border: InputBorder.none,
//                 ),
//               ),
//             ),
//           ),
//
//           // Chat List (Fetching from Firestore Users)
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance.collection('users').snapshots(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator());
//                 }
//
//                 if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                   return const Center(child: Text("No users found"));
//                 }
//
//                 // Filter users (excluding current user and applying search)
//                 var users = snapshot.data!.docs.where((doc) {
//                   var data = doc.data() as Map<String, dynamic>;
//                   bool isNotMe = doc.id != currentUserId;
//                   bool matchesSearch = data['name']
//                       .toString()
//                       .toLowerCase()
//                       .contains(searchController.text.toLowerCase());
//                   return isNotMe && matchesSearch;
//                 }).toList();
//
//                 return ListView.builder(
//                   itemCount: users.length,
//                   itemBuilder: (context, index) {
//                     var user = users[index].data() as Map<String, dynamic>;
//                     String receiverId = users[index].id;
//
//                     return ListTile(
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => ChatDetailScreen(
//                               name: user['name'] ?? "User",
//                               receiverId: receiverId,
//                             ),
//                           ),
//                         );
//                       },
//                       leading: const CircleAvatar(
//                         backgroundColor: Color(0xff075E54),
//                         child: Icon(Icons.person, color: Colors.white),
//                       ),
//                       title: Text(
//                         user['name'] ?? "User",
//                         style: const TextStyle(fontWeight: FontWeight.bold),
//                       ),
//                       subtitle: Text(user['email'] ?? ""),
//                       trailing: const Icon(Icons.chevron_right, size: 20),
//                     );
//                   },
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:whatshapui/service/chatscreen.dart';
// import 'package:whatshapui/service/chatservice.dart';
//
// class UsersScreen extends StatelessWidget {
//   const UsersScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     final currentUid = FirebaseAuth.instance.currentUser!.uid;
//     final ChatService chatService = ChatService();
//
//     return Scaffold(
//       backgroundColor: Colors.black12,
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance.collection('users').snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }
//
//           final users = snapshot.data!.docs
//               .where((doc) => doc.id != currentUid)
//               .toList();
//
//           if (users.isEmpty) {
//             return const Center(child: Text("No other users found"));
//           }
//
//           return ListView.builder(
//             itemCount: users.length,
//             itemBuilder: (context, index) {
//               final userDoc = users[index];
//               final userData = userDoc.data() as Map<String, dynamic>;
//
//               final name = userData['name'] ?? userData['displayName'] ?? 'Unknown';
//               final email = userData['email'] ?? 'No email';
//
//               String chatId = chatService.getChatId(currentUid, userDoc.id);
//
//               return StreamBuilder<DocumentSnapshot>(
//                 stream: FirebaseFirestore.instance
//                     .collection('chats')
//                     .doc(chatId)
//                     .snapshots(),
//                 builder: (context, chatSnapshot) {
//                   int unread = 0;
//
//                   if (chatSnapshot.hasData && chatSnapshot.data!.exists) {
//                     // SAFE ACCESS: Convert to Map first to avoid "field does not exist" error
//                     final chatData = chatSnapshot.data!.data() as Map<String, dynamic>?;
//                     unread = chatData?["unread_$currentUid"] ?? 0;
//                   }
//
//                   return ListTile(
//
//                     leading: const CircleAvatar(
//                       backgroundColor: Colors.grey,
//                       child: Icon(Icons.person),
//                     ),
//                     title: Text(name),
//                     subtitle: Text(email),
//                     trailing: unread > 0
//                         ? CircleAvatar(
//                       radius: 12,
//                       backgroundColor: Colors.red,
//                       child: Text(
//                         unread.toString(),
//
//                         style: const TextStyle(
//                             color: Colors.white, fontSize: 12),
//                       ),
//                     )
//                         : null,
//                     onTap: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (_) => ChatScreen(
//                             receiverId: userDoc.id,
//                             receiverName: name,
//                           ),
//                         ),
//                       );
//                     },
//                   );
//                 },
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:whatshapui/service/chatscreen.dart';
import 'package:whatshapui/service/chatservice.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {

  final currentUid = FirebaseAuth.instance.currentUser!.uid;
  final ChatService chatService = ChatService();

  String searchQuery = "";

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.black12,
      body: Column(
        children: [

          ///  SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              onChanged: (value){
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: "Search user...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(22),
                    borderSide: BorderSide.none
                ),
              ),
            ),
          ),

          /// USERS LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('users').snapshots(),
              builder: (context, snapshot) {

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final users = snapshot.data!.docs.where((doc) {

                  if(doc.id == currentUid) return false;

                  final data = doc.data() as Map<String,dynamic>;
                  final name = (data['name'] ?? data['displayName'] ?? "").toString().toLowerCase();

                  return name.contains(searchQuery);

                }).toList();

                if (users.isEmpty) {
                  return const Center(child: Text("No users found"));
                }

                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {

                    final userDoc = users[index];
                    final userData = userDoc.data() as Map<String, dynamic>;

                    final name = userData['name'] ?? userData['displayName'] ?? 'Unknown';
                    final email = userData['email'] ?? 'No email';

                    String chatId = chatService.getChatId(currentUid, userDoc.id);

                    return StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('chats')
                          .doc(chatId)
                          .snapshots(),
                      builder: (context, chatSnapshot) {

                        int unread = 0;

                        if (chatSnapshot.hasData && chatSnapshot.data!.exists) {
                          final chatData = chatSnapshot.data!.data() as Map<String, dynamic>?;
                          unread = chatData?["unread_$currentUid"] ?? 0;
                        }

                        return ListTile(

                          leading: const CircleAvatar(
                            backgroundColor: Colors.grey,
                            child: Icon(Icons.person),
                          ),

                          title: Text(name),

                          subtitle: Text(email),

                          trailing: unread > 0
                              ? CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.red,
                            child: Text(
                              unread.toString(),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12),
                            ),
                          )
                              : null,

                          onTap: () {

                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChatScreen(
                                  receiverId: userDoc.id,
                                  receiverName: name,
                                ),
                              ),
                            );

                          },
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}