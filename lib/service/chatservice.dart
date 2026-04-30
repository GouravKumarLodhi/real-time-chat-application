import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:googleapis_auth/auth_io.dart' as auth;

class ChatService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String get currentUid => FirebaseAuth.instance.currentUser!.uid;

  // --- FULL SERVICE ACCOUNT JSON ---
  final Map<String, dynamic> _serviceAccountJson = {
    "type": "service_account",
    "project_id": "whatshap1-7ef74",
    "private_key_id": "e145edcda7823ae0f9fc4ab7ab4fabe3ec4c29c2",
    "private_key": "-----BEGIN PRIVATE KEY-----\nMIIEvgIBADANBgkqhkiG9w0BAQEFAASCBKgwggSkAgEAAoIBAQDSwWwRzhV7WF1B\nImBcqb/NjBebYYUhvxqjTy4DFdkOaB0o7KcrbLJmlRa3MVA51BSzIHat1FiTWxo7\niOS6hEGz6ettnpqJuYtsDYY8PdoLTvD7cdXS2/ef7L7otfYFvi1NmFT9zoqF5ZnE\ntLaevi3Nh1L89pSOQvVt/FFkg68R8m4ZDFxLqyh1I4F5Enx9S7R6Z+BXBPedJkrm\nCCu9JiCNaRPx/JC5PY2aXpMSqgGZxrdigATwGOntQ7qXcRmvXwBIEfmrm+RoV8MF\nLddbPswXFC6Gc3xZkVUgGaARXdeqnsksYyGmkxMuiogPfnwCsG4hyolRsacHaPH5\n2QrpaBmHAgMBAAECggEAFqlQnFDV/id1Y4cK6HvM0WZiYBqUzO5LssqqmQ9U1wKP\n5sdyKYOsYnEJJRU1hKT5aCdcoM/9NDRZYOm/z7m1MjS7/qiirPNupTrbt7Izi1Vn\nfl9Hor7J5KrOqPQZKkCVhiCT5vSPRYV3dW9fAY5TxiPqYvkv5mTBwhvy3oV1oiQG\nsQYP+oZkTAwBJR7F4KnqKtaRp3KlpEXxKE6QkUoCnhef1opQfFZxPfP0Y36tmk9t\nauG6b8/SJ1/y2ayA0PTbMl1bMpPjgwORFT0NVIPJDNDv6sZfMqg9V9z9SbMhyiHh\n1h9oi7CQQtALg0JDmnnjhU/E0r4ccdVCvyub89J2LQKBgQDtyeGNQpDgvKQaRyZt\nvppAM4lVXexKi0jeOj4rbITFRbUMXq5kwMW5BieAkLm5//U9LNoBULTaIC0T5LMu\nDzxX8NcgXcKzJiLxstH5QqT6DlHH+C6vM8E3wIOnsV+nD62wo60oXUjYp1JCsXeD\nFGcyjZjVO/Q/hL7HSRlTqNIS1QKBgQDi5Yb2LRvZR1LmYdYOBtSpnBx+wQTG5vO4\ndIHjTla6t5FTj/Ul7CStirhgdT7WFMbQEpL/LU92/BmH9b+za8MC8qJ6tRi4sDMh\nhILmYGTFybGbwcpBL38pujNvpXGOm3+mRmouPMVXWmv/LpQQj0swQuk3p11SMyWE\nUKW8kJWQ6wKBgQC4QLxTVwcn/UQzUHqIgy7HHKgHy/VydacK+5p8z2O58J+vbBY5\n393V1tz5FCu14o3Gz2BFsKHSeygyx/3HbOrXQbmQTNa3No/RNTzapjdrw3i/OKIE\nBFhtuPDLGfgCXXW677kXE+GEb3KgVx9CJKcqVuncIM7MATJK/Wtwldnh2QKBgQDM\naeL8OEmFp+c83Vm+i1Led2GIpJaMJ5fdT0GRqosibq0D7ob6olOs8XQImriAoHk5\nDfLW6FhWJutNfQ43M9ed+UB+clcSVNPL15kiuicvtfVIEQAJWCQlULZ0WEYFJ3yK\nLZgNjfxwJWt0m98TSDWCBlYcKLE/lAqxuQKH7m6A/wKBgA9hJzR5kmOJvEBbd4ny\nyYOR4hsrVuYfiDi2ciAbflG3/vmThZD3/XuBGcR57YEWDfFr/vs56A7reM0wzQZB\nZg+c/R3SWWn99DsKiwPy/gNQvMwXu0SBqBWJ58qqYS9I67vfTPT4bEUMEF4nghVy\nIUsyNZFURaP+kalPnELloaa4\n-----END PRIVATE KEY-----\n",
    "client_email": "firebase-adminsdk-fbsvc@whatshap1-7ef74.iam.gserviceaccount.com",
    "token_uri": "https://oauth2.googleapis.com/token",
  };

  Future<String> _getAccessToken() async {
    final accountCredentials = auth.ServiceAccountCredentials.fromJson(_serviceAccountJson);
    final scopes = ['https://www.googleapis.com/auth/firebase.messaging'];
    final authClient = await auth.clientViaServiceAccount(accountCredentials, scopes);
    return authClient.credentials.accessToken.data;
  }

  String getChatId(String uid1, String uid2) {
    return uid1.compareTo(uid2) > 0 ? "${uid1}_$uid2" : "${uid2}_$uid1";
  }

  Future<void> sendMessage({required String receiverId, required String text}) async {
    String chatId = getChatId(currentUid, receiverId);
    await _firestore.collection('chats').doc(chatId).collection('messages').add({
      "senderId": currentUid,
      "text": text,
      "timestamp": FieldValue.serverTimestamp(),
      "isSeen": false,
    });

    await _firestore.collection('chats').doc(chatId).set({
      "lastMessage": text,
      "lastTime": FieldValue.serverTimestamp(),
      "unread_$receiverId": FieldValue.increment(1),
    }, SetOptions(merge: true));

    sendNotification(receiverId, text);
  }

  Future<void> sendNotification(String receiverId, String message) async {
    try {
      DocumentSnapshot receiverDoc = await _firestore.collection('users').doc(receiverId).get();
      DocumentSnapshot senderDoc = await _firestore.collection('users').doc(currentUid).get();

      if (receiverDoc.exists && senderDoc.exists) {
        String? fcmToken = receiverDoc.get('fcmToken');
        String senderName = senderDoc.get('name') ?? "Someone";

        if (fcmToken != null) {
          final accessToken = await _getAccessToken();
          final endpoint = "https://fcm.googleapis.com/v1/projects/${_serviceAccountJson['project_id']}/messages:send";

          await http.post(
            Uri.parse(endpoint),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $accessToken',
            },
            body: jsonEncode({
              "message": {
                "token": fcmToken,
                "notification": {"body": message, "title": senderName},
                "android": {
                  "priority": "high",
                  "notification": {"sound": "default"}
                }
              }
            }),
          );
        }
      }
    } catch (e) {
      print("Notification error: $e");
    }
  }

  Future<void> setTypingStatus(String receiverId, bool isTyping) async {
    String chatId = getChatId(currentUid, receiverId);
    await _firestore.collection('chats').doc(chatId).set({"typing_$currentUid": isTyping}, SetOptions(merge: true));
  }

  Stream<bool> getTypingStatus(String receiverId) {
    String chatId = getChatId(currentUid, receiverId);
    return _firestore.collection('chats').doc(chatId).snapshots().map((s) => s.data()?["typing_$receiverId"] ?? false);
  }

  Future<void> markAsSeen(String receiverId) async {
    String chatId = getChatId(currentUid, receiverId);
    await _firestore.collection('chats').doc(chatId).set({"unread_$currentUid": 0}, SetOptions(merge: true));
  }

  Future<void> clearChat(String receiverId) async {
    String chatId = getChatId(currentUid, receiverId);
    var msgs = await _firestore.collection('chats').doc(chatId).collection('messages').get();
    for (var doc in msgs.docs) { await doc.reference.delete(); }
  }
}
