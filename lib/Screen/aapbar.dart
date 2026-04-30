import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WhatsAppAppBar extends StatelessWidget
    implements PreferredSizeWidget {

  final PreferredSizeWidget? tabBar;

  const WhatsAppAppBar({super.key, this.tabBar});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor:Colors.green,
      title: const Text("Infinix Chat"),
      actions: [
        const Icon(Icons.camera_alt),
        const SizedBox(width: 15),

        PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == "logout") {
              await FirebaseAuth.instance.signOut();
            }
          },
          itemBuilder: (context) => const [

            PopupMenuItem(
              value: "settings",
              child: Text("Settings"),
            ),
            PopupMenuItem(
              value: "about",
              child: Text("About"),
            ),
            PopupMenuItem(
              value: "help",
              child: Text("Help"),
            ),
            PopupMenuItem(
              value: "privacy",
              child: Text("Privacy Policy"),

            ),
            PopupMenuItem(
              value: "logout",
              child: Text("Logout"),
            ),
          ],
        ),
      ],
      bottom: tabBar,
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (tabBar?.preferredSize.height ?? 0.0));
}
