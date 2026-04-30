import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:whatshapui/service/chatservice.dart';

class ChatScreen extends StatefulWidget {
  final String receiverId;
  final String receiverName;

  const ChatScreen({
    super.key,
    required this.receiverId,
    required this.receiverName,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ChatService _chatService = ChatService();
  late Stream<QuerySnapshot> _messageStream;
  Timer? _typingTimer;

  String get currentUid => FirebaseAuth.instance.currentUser!.uid;

  String get chatId => currentUid.compareTo(widget.receiverId) > 0
      ? "${currentUid}_${widget.receiverId}"
      : "${widget.receiverId}_$currentUid";

  @override
  void initState() {
    super.initState();
    
    _messageStream = FirebaseFirestore.instance
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();

    // Listen for new messages to mark them as seen in real-time
    _messageStream.listen((snapshot) {
      if (mounted) {
        _chatService.markAsSeen(widget.receiverId);
      }
    });

    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (_controller.text.isNotEmpty) {
      _chatService.setTypingStatus(widget.receiverId, true);

      _typingTimer?.cancel();
      _typingTimer = Timer(const Duration(seconds: 2), () {
        _chatService.setTypingStatus(widget.receiverId, false);
      });
    } else {
      _chatService.setTypingStatus(widget.receiverId, false);
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _chatService.setTypingStatus(widget.receiverId, false);
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  String formatTimestamp(Timestamp? timestamp) {
    if (timestamp == null) return "";
    var date = timestamp.toDate();
    return DateFormat('hh:mm a').format(date);
  }

  void _showClearChatDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Clear Chat?"),
        content: const Text("Are you sure you want to delete all messages in this chat?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _chatService.clearChat(widget.receiverId);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Chat cleared")),
                );
              }
            },
            child: const Text("Clear", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.receiverName),
            StreamBuilder<bool>(
              stream: _chatService.getTypingStatus(widget.receiverId),
              builder: (context, snapshot) {
                if (snapshot.data == true) {
                  return const Text(
                    "typing...",
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  );
                }
                return const SizedBox();
              },
            ),
          ],
        ),
        backgroundColor: const Color(0xff075E54),
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'clear') {
                _showClearChatDialog();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear',
                child: Text("Clear Chat"),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          /// REAL-TIME CHAT
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _messageStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final messages = snapshot.data!.docs;

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 10, bottom: 10),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final data = msg.data() as Map<String, dynamic>;

                    bool isMe = data['senderId'] == currentUid;
                    bool isSeen = data['isSeen'] ?? false;
                    bool isDeleted = data['isDeleted'] ?? false;
                    Timestamp? timestamp = data['timestamp'] as Timestamp?;

                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                            vertical: 4, horizontal: 10),
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 12),
                        constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.7),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.green[100] : Colors.white,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(12),
                            topRight: const Radius.circular(12),
                            bottomLeft: isMe
                                ? const Radius.circular(12)
                                : const Radius.circular(0),
                            bottomRight: isMe
                                ? const Radius.circular(0)
                                : const Radius.circular(12),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 2,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isDeleted
                                  ? "This message was deleted"
                                  : data['text'] ?? '',
                              style: TextStyle(
                                fontSize: 16,
                                color: isDeleted ? Colors.grey : Colors.black,
                                fontStyle: isDeleted
                                    ? FontStyle.italic
                                    : FontStyle.normal,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  formatTimestamp(timestamp),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                if (isMe) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.done_all,
                                    size: 14,
                                    color: isSeen ? Colors.blue : Colors.grey,
                                  ),
                                ]
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          /// 🔥 INPUT
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.black12, blurRadius: 4, offset: Offset(0, -1))
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Type message...",
                      border: InputBorder.none,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.green),
                  onPressed: () async {
                    if (_controller.text.trim().isNotEmpty) {
                      await _chatService.sendMessage(
                        receiverId: widget.receiverId,
                        text: _controller.text.trim(),
                      );
                      _controller.clear();
                      _chatService.setTypingStatus(widget.receiverId, false);
                    }
                  },
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
