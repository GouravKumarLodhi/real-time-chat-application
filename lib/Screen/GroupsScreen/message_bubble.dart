import 'package:flutter/material.dart';

class MessageBubble extends StatelessWidget {

  final bool isMe;
  final String text;
  final String senderName;
  final String time;

  const MessageBubble({
    super.key,
    required this.isMe,
    required this.text,
    required this.senderName,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isMe ? Colors.green[100] : Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 2)
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            if (!isMe)
              Text(
                senderName,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey,
                    fontSize: 12),
              ),

            Text(text),

            Text(
              time,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            ),

          ],
        ),
      ),
    );
  }
}