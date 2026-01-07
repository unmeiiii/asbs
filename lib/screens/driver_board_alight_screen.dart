import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DriverBoardAlightScreen extends StatefulWidget {
  final String busId;
  final String tripId;

  const DriverBoardAlightScreen({
    super.key,
    required this.busId,
    required this.tripId,
  });

  @override
  State<DriverBoardAlightScreen> createState() =>
      _DriverBoardAlightScreenState();
}

class _DriverBoardAlightScreenState extends State<DriverBoardAlightScreen> {
  final studentIdController = TextEditingController();

  // =========================
  // BOARD STUDENT
  // =========================
  Future<void> boardStudent() async {
    try {
      final studentId = studentIdController.text.trim();
      final driverId = FirebaseAuth.instance.currentUser!.uid;

      if (studentId.isEmpty) {
        throw Exception('Student ID is required');
      }

      // Check student status
      final statusDoc = await FirebaseFirestore.instance
          .collection('student_status')
          .doc(studentId)
          .get();

      if (!statusDoc.exists) {
        throw Exception('Student not registered');
      }

      final statusData = statusDoc.data()!;
      if (statusData['busId'] != widget.busId) {
        throw Exception('Student assigned to another bus');
      }

      if (statusData['status'] == 'ON_BUS') {
        throw Exception('Student already on bus');
      }

      // Check subscription
      final parentId = statusData['parentId'];
      final childDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(parentId)
          .collection('children')
          .doc(studentId)
          .get();

      if (!childDoc.exists || childDoc['subscriptionStatus'] != 'ACTIVE') {
        throw Exception('Subscription expired');
      }

      // Update student status
      await FirebaseFirestore.instance
          .collection('student_status')
          .doc(studentId)
          .update({
            'status': 'ON_BUS',
            'lastAction': 'BOARD',
            'timestamp': FieldValue.serverTimestamp(),
          });

      // Log event
      await FirebaseFirestore.instance
          .collection('buses')
          .doc(widget.busId)
          .collection('events')
          .add({
            'studentId': studentId,
            'action': 'BOARD',
            'tripId': widget.tripId,
            'driverId': driverId,
            'timestamp': FieldValue.serverTimestamp(),
          });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Student boarded')));

      studentIdController.clear();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  // =========================
  // ALIGHT STUDENT
  // =========================
  Future<void> alightStudent() async {
    try {
      final studentId = studentIdController.text.trim();
      final driverId = FirebaseAuth.instance.currentUser!.uid;

      if (studentId.isEmpty) {
        throw Exception('Student ID is required');
      }

      final statusDoc = await FirebaseFirestore.instance
          .collection('student_status')
          .doc(studentId)
          .get();

      if (!statusDoc.exists) {
        throw Exception('Student not registered');
      }

      final statusData = statusDoc.data()!;
      if (statusData['status'] != 'ON_BUS') {
        throw Exception('Student is not on bus');
      }

      // Update student status
      await FirebaseFirestore.instance
          .collection('student_status')
          .doc(studentId)
          .update({
            'status': 'OFF_BUS',
            'lastAction': 'ALIGHT',
            'timestamp': FieldValue.serverTimestamp(),
          });

      // Log event
      await FirebaseFirestore.instance
          .collection('buses')
          .doc(widget.busId)
          .collection('events')
          .add({
            'studentId': studentId,
            'action': 'ALIGHT',
            'tripId': widget.tripId,
            'driverId': driverId,
            'timestamp': FieldValue.serverTimestamp(),
          });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Student alighted')));

      studentIdController.clear();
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
      appBar: AppBar(title: const Text('Board / Alight Student')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: studentIdController,
              decoration: const InputDecoration(
                labelText: 'Student ID',
                hintText: 'e.g. S001',
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(onPressed: boardStudent, child: const Text('BOARD')),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: alightStudent,
              child: const Text('ALIGHT'),
            ),
          ],
        ),
      ),
    );
  }
}
