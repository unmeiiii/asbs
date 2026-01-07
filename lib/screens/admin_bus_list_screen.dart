import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'admin_add_bus_screen.dart';
import 'app_bar_with_logout.dart';

class AdminBusListScreen extends StatelessWidget {
  const AdminBusListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBarWithLogout(title: 'Manage Buses'),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AdminAddBusScreen(),
            ),
          );
        },
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('buses')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No buses added yet'));
          }

          return ListView(
            children: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.directions_bus),
                  title: Text(data['busCode']),
                  subtitle: Text(
                    'Plate: ${data['plateNumber']} • Seats: ${data['capacity']}',
                  ),
                  trailing: Switch(
                    value: data['active'],
                    onChanged: (value) {
                      FirebaseFirestore.instance
                          .collection('buses')
                          .doc(doc.id)
                          .update({'active': value});
                    },
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
