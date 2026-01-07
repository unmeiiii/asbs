import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'parent_children_screen.dart';
import 'parent_track_screen.dart';
import 'add_child_screen.dart';
import 'login_screen.dart';

class ParentMainScreen extends StatefulWidget {
  const ParentMainScreen({super.key});

  @override
  State<ParentMainScreen> createState() => _ParentMainScreenState();
}

class _ParentMainScreenState extends State<ParentMainScreen> {
  int currentIndex = 0;

  // 🔹 Switch back to Children tab
  void goToChildrenTab() {
    setState(() {
      currentIndex = 0;
    });
  }

  void logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const ParentChildrenScreen(),
      const ParentTrackScreen(),
      AddChildScreen(onChildAdded: goToChildrenTab), // ✅ FIX
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Parent Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),
      body: pages[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Children',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map),
            label: 'Track',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'Add Child',
          ),
        ],
      ),
    );
  }
}
