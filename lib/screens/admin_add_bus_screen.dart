import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_bar_with_logout.dart';

class AdminAddBusScreen extends StatefulWidget {
  const AdminAddBusScreen({super.key});

  @override
  State<AdminAddBusScreen> createState() => _AdminAddBusScreenState();
}

class _AdminAddBusScreenState extends State<AdminAddBusScreen> {
  final TextEditingController busCodeController = TextEditingController();
  final TextEditingController plateController = TextEditingController();
  final TextEditingController capacityController = TextEditingController();

  bool isSaving = false;

  Future<void> saveBus() async {
    final busCode = busCodeController.text.trim();
    final plate = plateController.text.trim();
    final capacity = int.tryParse(capacityController.text.trim());

    if (busCode.isEmpty || plate.isEmpty || capacity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields correctly')),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      await FirebaseFirestore.instance.collection('buses').add({
        'busCode': busCode,
        'plateNumber': plate,
        'capacity': capacity,
        'type': 'Van', // your requirement
        'active': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBarWithLogout(title: 'Add Bus'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: busCodeController,
              decoration: const InputDecoration(
                labelText: 'Bus Code',
                hintText: 'e.g. BUS-01',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: plateController,
              decoration: const InputDecoration(
                labelText: 'Number Plate',
                hintText: 'e.g. WXY 1234',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: capacityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Seating Capacity',
                hintText: 'e.g. 12',
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveBus,
                child: isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Save Bus'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
