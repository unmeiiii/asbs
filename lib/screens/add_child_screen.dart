import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddChildScreen extends StatefulWidget {
  final VoidCallback onChildAdded; // 🔴 ADD THIS

  const AddChildScreen({
    super.key,
    required this.onChildAdded, // 🔴 ADD THIS
  });

  @override
  State<AddChildScreen> createState() => _AddChildScreenState();
}

class _AddChildScreenState extends State<AddChildScreen> {
  final TextEditingController studentNameController = TextEditingController();
  final String parentId = FirebaseAuth.instance.currentUser!.uid;

  List<QueryDocumentSnapshot> buses = [];
  String? selectedBusId;
  bool isLoadingBuses = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadBuses();
  }

  Future<void> loadBuses() async {
    final snapshot =
    await FirebaseFirestore.instance.collection('buses').get();

    setState(() {
      buses = snapshot.docs;
      isLoadingBuses = false;
    });
  }

  Future<String> generateStudentId() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(parentId)
        .collection('children')
        .get();

    final count = snapshot.docs.length + 1;
    return 'S${count.toString().padLeft(3, '0')}';
  }

  Future<void> saveChild() async {
    if (isSaving) return;

    try {
      final studentName = studentNameController.text.trim();

      if (studentName.isEmpty) {
        throw Exception('Student name is required');
      }

      if (selectedBusId == null) {
        throw Exception('Please select a bus');
      }

      setState(() => isSaving = true);

      final studentId = await generateStudentId();

      await FirebaseFirestore.instance
          .collection('users')
          .doc(parentId)
          .collection('children')
          .doc(studentId)
          .set({
        'studentName': studentName,
        'busId': selectedBusId,
        'subscriptionExpiry': null,
        'subscriptionStatus': 'INACTIVE',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance
          .collection('student_status')
          .doc(studentId)
          .set({
        'parentId': parentId,
        'busId': selectedBusId,
        'status': 'OFF_BUS',
        'lastAction': 'NONE',
        'timestamp': null,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Child added successfully (ID: $studentId)')),
      );

      widget.onChildAdded(); // 🔴 SWITCH TAB SAFELY

    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Child')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: studentNameController,
              decoration: const InputDecoration(labelText: 'Student Name'),
            ),
            const SizedBox(height: 20),

            isLoadingBuses
                ? const CircularProgressIndicator()
                : DropdownButtonFormField<String>(
              decoration:
              const InputDecoration(labelText: 'Select Bus'),
              value: selectedBusId,
              items: buses.map((bus) {
                final data = bus.data() as Map<String, dynamic>;
                return DropdownMenuItem<String>(
                  value: bus.id,
                  child: Text(
                    '${data['busCode']} • Seats ${data['capacity']}',
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => selectedBusId = value);
              },
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveChild,
                child: isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Child'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
