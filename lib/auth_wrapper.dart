import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'screens/login_screen.dart';
import 'screens/parent_home.dart';
import 'screens/driver_home.dart';
import 'screens/admin_dashboard.dart';
import 'screens/parent_shell_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // 🔴 Not logged in
    if (user == null) {
      return const LoginScreen();
    }

    // 🔵 Logged in → get role
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(
            body: Center(
              child: Text(
                'User profile not found.\nPlease contact admin.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;
        final role = data['role'];

        // 👨‍👩‍👧 Parent
        if (role == 'parent') {
          return const ParentShellScreen();
        }

        // 🚌 Driver
        if (role == 'driver') {
          return const DriverHome();
        }

        // 🛠 Admin
        if (role == 'admin') {
          return const AdminDashboard();
        }

        return const Scaffold(
          body: Center(child: Text('Invalid user role')),
        );
      },
    );
  }
}
