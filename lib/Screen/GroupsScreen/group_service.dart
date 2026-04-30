import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class GroupService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String currentUid = FirebaseAuth.instance.currentUser!.uid;

  Future<void> createGroup(String name) async {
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
  }

  Future<void> sendGroupMessage({
    required String groupId,
    required String message,
  }) async {
    var userDoc = await _firestore.collection("users").doc(currentUid).get();
    String senderName = userDoc.get("name") ?? "Unknown";

    await _firestore
        .collection("groups")
        .doc(groupId)
        .collection("messages")
        .add({
      "senderId": currentUid,
      "senderName": senderName,
      "text": message,
      "timestamp": FieldValue.serverTimestamp(),
    });

    DocumentSnapshot groupDoc = await _firestore.collection("groups").doc(groupId).get();
    String groupName = groupDoc.get("name") ?? "Group";

    await _firestore.collection("groups").doc(groupId).update({
      "lastMessage": "$senderName: $message",
      "lastMessageTime": FieldValue.serverTimestamp(),
    });

    // Send notifications to all members
    List members = groupDoc.get("members") ?? [];
    for (String memberId in members) {
      if (memberId != currentUid) {
        sendNotification(memberId, message, "$senderName ($groupName)");
      }
    }
  }

  Future<void> sendNotification(String receiverId, String message, String title) async {
    try {
      DocumentSnapshot userDoc = await _firestore.collection('users').doc(receiverId).get();
      if (userDoc.exists) {
        String? fcmToken = userDoc.get('fcmToken');
        if (fcmToken != null && fcmToken.isNotEmpty) {
          // IMPORTANT: Replace with your actual Server Key from Firebase Console
          const String serverKey = 'YOUR_FIREBASE_SERVER_KEY';

          await http.post(
            Uri.parse('https://fcm.googleapis.com/fcm/send'),
            headers: <String, String>{
              'Content-Type': 'application/json',
              'Authorization': 'key=$serverKey',
            },
            body: jsonEncode({
              'notification': {
                'body': message,
                'title': title,
                'sound': 'default',
              },
              'priority': 'high',
              'to': fcmToken,
            }),
          );
        }
      }
    } catch (e) {
      print("Error sending notification: $e");
    }
  }
}
