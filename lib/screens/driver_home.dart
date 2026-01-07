import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../auth_wrapper.dart';
import 'driver_trip_dashboard.dart';
import 'driver_trip_screen.dart';

class DriverHome extends StatelessWidget {
  const DriverHome({super.key});

  @override
  Widget build(BuildContext context) {
    final driverId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Driver Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              if (!context.mounted) return;

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const AuthWrapper()),
                    (route) => false,
              );
            },
          ),
        ],
      ),


      body: FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance
            .collection('trips')
            .where('driverId', isEqualTo: driverId)
            .where('status', isEqualTo: 'ACTIVE')
            .limit(1)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // =========================
          // ACTIVE TRIP FOUND
          // =========================
          if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
            final trip = snapshot.data!.docs.first;
            final data = trip.data() as Map<String, dynamic>;

            // 🚀 Redirect to NEW dashboard
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => DriverTripDashboard(
                    tripId: trip.id,
                    busId: data['busId'],
                  ),
                ),
              );
            });

            return const SizedBox(); // Prevent rebuild loop
          }

          // =========================
          // NO ACTIVE TRIP
          // =========================
          return Center(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start Trip'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DriverTripScreen(),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
