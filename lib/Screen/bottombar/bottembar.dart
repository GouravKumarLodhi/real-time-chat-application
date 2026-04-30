import 'package:flutter/material.dart';

class WhatsAppBottomBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const WhatsAppBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: currentIndex,
      selectedItemColor: const Color(0xff075E54),
      unselectedItemColor: Colors.black,
      backgroundColor: Colors.green,
      type: BottomNavigationBarType.fixed,
      onTap: onTap,
      items: const [
        BottomNavigationBarItem(
            icon: Icon(Icons.chat), label: "Chats"),
        BottomNavigationBarItem(
            icon: Icon(Icons.groups), label: "Groups"),
        BottomNavigationBarItem(
            icon: Icon(Icons.call), label: "Calls"),
        BottomNavigationBarItem(
            icon: Icon(Icons.person), label: "Profile"),

      ],
    );
  }
}