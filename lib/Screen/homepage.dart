import 'package:flutter/material.dart';
import 'package:whatshapui/Screen/aapbar.dart';
import 'package:whatshapui/Screen/bottombar/chats/Chat.dart';
import 'package:whatshapui/Screen/bottombar/Profile.dart';
import 'package:whatshapui/Screen/bottombar/bottembar.dart';
import 'package:whatshapui/Screen/bottombar/calls.dart';
import 'package:whatshapui/Screen/bottombar/group.dart';
import 'package:whatshapui/service/userlist.dart';

class WhatsAppHome extends StatefulWidget {
  const WhatsAppHome({super.key});

  @override
  State<WhatsAppHome> createState() => _WhatsAppHomeState();
}

class _WhatsAppHomeState extends State<WhatsAppHome> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const WhatsAppAppBar(tabBar: null),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          UsersScreen(),
          GroupScreen(),
          Call(),
          WhatsAppProfileScreen(),

        ],
      ),
      bottomNavigationBar: WhatsAppBottomBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
