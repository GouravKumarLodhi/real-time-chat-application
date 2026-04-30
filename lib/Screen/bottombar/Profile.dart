import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WhatsAppProfileScreen extends StatefulWidget {
  const WhatsAppProfileScreen({super.key});

  @override
  State<WhatsAppProfileScreen> createState() =>
      _WhatsAppProfileScreenState();
}

class _WhatsAppProfileScreenState
    extends State<WhatsAppProfileScreen> {

  bool isUploading = false;
  bool isEditing = false;
  String? localImagePath;

  final TextEditingController nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadSavedImage();
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  // 🔹 Load saved image from SharedPreferences
  Future<void> loadSavedImage() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      localImagePath = prefs.getString("profile_image");
    });
  }

  // 🔹 Pick image and save locally
  Future<void> uploadProfileImage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final picked =
    await ImagePicker().pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    setState(() => isUploading = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("profile_image", picked.path);

    setState(() {
      localImagePath = picked.path;
      isUploading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text("User not logged in")),
      );
    }

    return Scaffold(
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data =
          snapshot.data!.data() as Map<String, dynamic>?;

          // ✅ Sync controller with Firestore (only when NOT editing)
          if (!isEditing && data != null) {
            nameController.text = data['name'] ?? "";
          }

          return SingleChildScrollView(
            child: Column(
              children: [

                const SizedBox(height: 40),

                // 🔵 Profile Image
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: localImagePath != null
                          ? FileImage(File(localImagePath!))
                          : const AssetImage("assets/img")
                      as ImageProvider,
                    ),

                    GestureDetector(
                      onTap: uploadProfileImage,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF25D366),
                        ),
                        child: isUploading
                            ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // 🔵 Name
                ListTile(
                  leading: const Icon(Icons.person,
                      color: Color(0xFF075E54)),
                  title: const Text("Name"),
                  subtitle: isEditing
                      ? TextField(
                    controller: nameController,
                    autofocus: true,
                  )
                      : Text(data?['name'] ?? ""),
                  trailing: IconButton(
                    icon: Icon(
                        isEditing ? Icons.check : Icons.edit),
                    onPressed: () async {

                      if (isEditing) {
                        await FirebaseFirestore.instance
                            .collection("users")
                            .doc(user.uid)
                            .update({
                          "name": nameController.text.trim()
                        });
                      }

                      setState(() {
                        isEditing = !isEditing;
                      });
                    },
                  ),
                ),

                const Divider(),

                // 🔵 Phone
                ListTile(
                  leading: const Icon(Icons.phone,
                      color: Color(0xFF075E54)),
                  title: const Text("Phone"),
                  subtitle: Text(data?['phone'] ?? ""),
                ),

                const Divider(),

                // 🔵 Email
                ListTile(
                  leading: const Icon(Icons.email,
                      color: Color(0xFF075E54)),
                  title: const Text("Email"),
                  subtitle: Text(user.email ?? ""),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}