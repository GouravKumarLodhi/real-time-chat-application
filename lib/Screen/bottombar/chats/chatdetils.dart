// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:intl/intl.dart';
// import 'package:whatshapui/service/chatservice.dart';
//
// class ChatDetailScreen extends StatefulWidget {
//   final String name;
//   final String receiverId;
//
//   const ChatDetailScreen({super.key, required this.name, required this.receiverId});
//
//   @override
//   State<ChatDetailScreen> createState() => _ChatDetailScreenState();
// }
//
// class _ChatDetailScreenState extends State<ChatDetailScreen> {
//   final TextEditingController _controller = TextEditingController();
//   final ChatService _chatService = ChatService();
//   final ScrollController _scrollController = ScrollController();
//   final String currentUserId = FirebaseAuth.instance.currentUser!.uid;
//
//   void sendMessage() async {
//     if (_controller.text.trim().isEmpty) return;
//
//     String msg = _controller.text.trim();
//     _controller.clear();
//
//     await _chatService.sendMessage(
//       receiverId: widget.receiverId,
//       text: msg,
//     );
//
//     _scrollToBottom();
//   }
//
//   void _scrollToBottom() {
//     if (_scrollController.hasClients) {
//       _scrollController.animateTo(
//         _scrollController.position.maxScrollExtent,
//         duration: const Duration(milliseconds: 300),
//         curve: Curves.easeOut,
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     String chatId = _chatService.getChatId(currentUserId, widget.receiverId);
//
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: const Color(0xff075E54),
//         title: Row(
//           children: [
//             const CircleAvatar(
//               backgroundColor: Colors.white,
//               child: Icon(Icons.person, color: Color(0xff075E54)),
//             ),
//             const SizedBox(width: 10),
//             Text(widget.name),
//           ],
//         ),
//       ),
//       body: Column(
//         children: [
//           /// Messages Area (Real-time from Firestore)
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: FirebaseFirestore.instance
//                   .collection('chats')
//                   .doc(chatId)
//                   .collection('messages')
//                   .orderBy('timestamp', descending: false)
//                   .snapshots(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator());
//                 }
//
//                 if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                   return const Center(child: Text("No messages yet"));
//                 }
//
//                 var docs = snapshot.data!.docs;
//
//                 return ListView.builder(
//                   controller: _scrollController,
//                   padding: const EdgeInsets.all(10),
//                   itemCount: docs.length,
//                   itemBuilder: (context, index) {
//                     var data = docs[index].data() as Map<String, dynamic>;
//                     bool isMe = data['senderId'] == currentUserId;
//
//                     return Align(
//                       alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
//                       child: Container(
//                         margin: const EdgeInsets.symmetric(vertical: 5),
//                         padding: const EdgeInsets.all(10),
//                         decoration: BoxDecoration(
//                           color: isMe ? const Color(0xffDCF8C6) : Colors.white,
//                           borderRadius: BorderRadius.circular(10),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black.withOpacity(0.05),
//                               blurRadius: 2,
//                               spreadRadius: 1,
//                             )
//                           ],
//                         ),
//                         child: Column(
//                           crossAxisAlignment:
//                               isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//                           children: [
//                             Text(data['text'] ?? ""),
//                             const SizedBox(height: 2),
//                             Text(
//                               data['timestamp'] != null
//                                   ? DateFormat('hh:mm a').format(
//                                       (data['timestamp'] as Timestamp).toDate())
//                                   : "",
//                               style: TextStyle(fontSize: 10, color: Colors.grey[600]),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   },
//                 );
//               },
//             ),
//           ),
//
//           /// Input Field
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
//             color: Colors.white,
//             child: SafeArea(
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Container(
//                       decoration: BoxDecoration(
//                         color: Colors.grey[100],
//                         borderRadius: BorderRadius.circular(25),
//                       ),
//                       child: TextField(
//                         controller: _controller,
//                         decoration: const InputDecoration(
//                           hintText: "Type a message",
//                           contentPadding: EdgeInsets.symmetric(horizontal: 20),
//                           border: InputBorder.none,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 5),
//                   CircleAvatar(
//                     backgroundColor: const Color(0xff075E54),
//                     child: IconButton(
//                       icon: const Icon(Icons.send, color: Colors.white),
//                       onPressed: sendMessage,
//                     ),
//                   )
//                 ],
//               ),
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }
