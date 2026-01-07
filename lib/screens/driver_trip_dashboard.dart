import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DriverTripDashboard extends StatefulWidget {
  final String tripId;
  final String busId;

  const DriverTripDashboard({
    super.key,
    required this.tripId,
    required this.busId,
  });

  @override
  State<DriverTripDashboard> createState() => _DriverTripDashboardState();
}

class _DriverTripDashboardState extends State<DriverTripDashboard> {
  bool trackingEnabled = true;
  String searchText = '';

  // =========================
  // END TRIP
  // =========================
  Future<void> endTrip() async {
    await FirebaseFirestore.instance
        .collection('trips')
        .doc(widget.tripId)
        .update({
      'status': 'ENDED',
      'endedAt': FieldValue.serverTimestamp(),
    });

    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final driverId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text('Bus ${widget.busId}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // =========================
            // TRACKING CARD
            // =========================
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade400,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.gps_fixed, color: Colors.white),
                      const SizedBox(width: 8),
                      const Text(
                        'TRACKING ACTIVE',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Switch(
                        value: trackingEnabled,
                        onChanged: (v) {
                          setState(() => trackingEnabled = v);
                        },
                        activeColor: Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: const [
                      _TrackingInfo(label: 'Latitude', value: '3.1390'),
                      _TrackingInfo(label: 'Longitude', value: '101.6869'),
                      _TrackingInfo(label: 'Speed', value: '0 km/h'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // =========================
            // ACTION BUTTONS
            // =========================
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Scan Student'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      // MOCK QR → just simulate boarding
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Mock scan: Tap student below'),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.stop),
                    label: const Text('End Trip'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: endTrip,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // =========================
            // STUDENTS ON BOARD
            // =========================
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Students On Board',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(height: 8),

            TextField(
              decoration: const InputDecoration(
                hintText: 'Search by name or ID',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() => searchText = value.toLowerCase());
              },
            ),

            const SizedBox(height: 12),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('student_status')
                  .where('busId', isEqualTo: widget.busId)
                  .where('status', isEqualTo: 'ON_BUS')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final students = snapshot.data!.docs.where((doc) {
                  final id = doc.id.toLowerCase();
                  return id.contains(searchText);
                }).toList();

                if (students.isEmpty) {
                  return const Text('No students on board');
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];

                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.green,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text(student.id),
                        subtitle: const Text('ON BOARD'),
                        trailing: const Icon(Icons.check_circle,
                            color: Colors.green),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// =========================
// SMALL HELPER WIDGET
// =========================
class _TrackingInfo extends StatelessWidget {
  final String label;
  final String value;

  const _TrackingInfo({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
