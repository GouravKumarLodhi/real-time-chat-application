import 'package:flutter/material.dart';

class Call extends StatefulWidget {
  const Call({super.key});

  @override
  State<Call> createState() => _CallsState();
}

class _CallsState extends State<Call> {

  final List<Map<String, dynamic>> callList = [
    {
      "name": "Rahul",
      "time": "Today, 10:30 AM",
      "type": "incoming",
      "isVideo": false,
      "image": "https://i.pravatar.cc/150?img=11"
    },
    {
      "name": "Office Team",
      "time": "Yesterday, 8:15 PM",
      "type": "missed",
      "isVideo": true,
      "image": "https://i.pravatar.cc/150?img=12"
    },
    {
      "name": "Amit",
      "time": "Monday, 5:40 PM",
      "type": "outgoing",
      "isVideo": false,
      "image": "https://i.pravatar.cc/150?img=13"
    },
  ];

  Icon getCallDirectionIcon(String type) {
    switch (type) {
      case "incoming":
        return const Icon(Icons.call_received, color: Colors.green, size: 18);
      case "outgoing":
        return const Icon(Icons.call_made, color: Colors.green, size: 18);
      case "missed":
        return const Icon(Icons.call_received, color: Colors.red, size: 18);
      default:
        return const Icon(Icons.call, size: 18);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: ListView.builder(
        itemCount: callList.length,
        itemBuilder: (context, index) {

          final call = callList[index];

          return ListTile(
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 15, vertical: 8),

            leading: CircleAvatar(
              radius: 28,
              backgroundImage: NetworkImage(call["image"]),
            ),

            title: Text(
              call["name"],
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold),
            ),

            subtitle: Row(
              children: [
                getCallDirectionIcon(call["type"]),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    call["time"],
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            trailing: Icon(
              call["isVideo"] ? Icons.videocam : Icons.call,
              color: const Color(0xff075E54),
            ),

            onTap: () {
              // Open call detail
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff25D366),
        onPressed: () {
          // Start new call
        },
        child: const Icon(Icons.add_ic_call),
      ),
    );
  }
}
