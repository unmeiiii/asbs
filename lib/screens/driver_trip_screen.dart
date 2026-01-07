import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'driver_board_alight_screen.dart';
import 'driver_student_list_screen.dart';

class DriverTripScreen extends StatefulWidget {
  const DriverTripScreen({super.key});

  @override
  State<DriverTripScreen> createState() => _DriverTripScreenState();
}

class _DriverTripScreenState extends State<DriverTripScreen> {
  List<QueryDocumentSnapshot> buses = [];
  String? selectedBusId;

  bool isLoadingBuses = true;
  bool isTripActive = false;
  String? activeTripId;

  @override
  void initState() {
    super.initState();
    loadAvailableBuses();
  }

  // =========================
  // LOAD ONLY AVAILABLE BUSES
  // =========================
  Future<void> loadAvailableBuses() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('buses')
        .where('status', isEqualTo: 'INACTIVE')
        .get();

    setState(() {
      buses = snapshot.docs;
      isLoadingBuses = false;
    });
  }

  // =========================
  // START TRIP (WITH SAFETY CHECK)
  // =========================
  Future<void> startTrip() async {
    try {
      if (selectedBusId == null) {
        throw Exception('Please select a route');
      }

      final driverId = FirebaseAuth.instance.currentUser!.uid;
      final busId = selectedBusId!;

      // 🔒 Backend safety check
      final busDoc = await FirebaseFirestore.instance
          .collection('buses')
          .doc(busId)
          .get();

      if (!busDoc.exists) {
        throw Exception('Bus does not exist');
      }

      if (busDoc['status'] == 'ACTIVE') {
        throw Exception('This route has already been taken by another driver');
      }

      final tripId = DateTime.now().millisecondsSinceEpoch.toString();

      // Update bus status
      await FirebaseFirestore.instance.collection('buses').doc(busId).update({
        'status': 'ACTIVE',
        'driverId': driverId,
        'activeTripId': tripId,
      });

      // Create trip record
      await FirebaseFirestore.instance
          .collection('buses')
          .doc(busId)
          .collection('trips')
          .doc(tripId)
          .set({
            'driverId': driverId,
            'startTime': FieldValue.serverTimestamp(),
            'status': 'ACTIVE',
          });

      setState(() {
        isTripActive = true;
        activeTripId = tripId;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Trip started successfully')),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  // =========================
  // END TRIP
  // =========================
  Future<void> endTrip() async {
    try {
      if (selectedBusId == null || activeTripId == null) return;

      final busId = selectedBusId!;

      await FirebaseFirestore.instance
          .collection('buses')
          .doc(busId)
          .collection('trips')
          .doc(activeTripId)
          .update({'endTime': FieldValue.serverTimestamp(), 'status': 'ENDED'});

      await FirebaseFirestore.instance.collection('buses').doc(busId).update({
        'status': 'INACTIVE',
        'driverId': null,
        'activeTripId': null,
      });

      setState(() {
        isTripActive = false;
        activeTripId = null;
        selectedBusId = null;
        isLoadingBuses = true;
      });

      // Reload available routes
      await loadAvailableBuses();

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Trip ended')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Driver Trip Control')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // BUS SELECTION
            if (isLoadingBuses)
              const CircularProgressIndicator()
            else if (buses.isEmpty)
              const Text(
                'No available routes at the moment',
                style: TextStyle(color: Colors.red, fontSize: 16),
              )
            else
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Select Route'),
                value: selectedBusId,
                items: buses.map((bus) {
                  return DropdownMenuItem<String>(
                    value: bus.id,
                    child: Text('${bus['busName']} - ${bus['route']}'),
                  );
                }).toList(),
                onChanged: isTripActive
                    ? null
                    : (value) {
                        setState(() {
                          selectedBusId = value;
                        });
                      },
              ),

            const SizedBox(height: 30),

            Text(
              isTripActive ? 'Trip is ACTIVE' : 'No active trip',
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 20),

            // START TRIP
            if (!isTripActive && buses.isNotEmpty)
              ElevatedButton(
                onPressed: startTrip,
                child: const Text('Start Trip'),
              ),

            // VIEW STUDENTS
            if (isTripActive)
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          DriverStudentListScreen(busId: selectedBusId!),
                    ),
                  );
                },
                child: const Text('View Eligible Students'),
              ),

            // BOARD / ALIGHT
            if (isTripActive)
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DriverBoardAlightScreen(
                        busId: selectedBusId!,
                        tripId: activeTripId!,
                      ),
                    ),
                  );
                },
                child: const Text('Board / Alight Student'),
              ),

            // END TRIP
            if (isTripActive)
              ElevatedButton(onPressed: endTrip, child: const Text('End Trip')),
          ],
        ),
      ),
    );
  }
}
