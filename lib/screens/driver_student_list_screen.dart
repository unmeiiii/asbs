import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DriverStudentListScreen extends StatelessWidget {
  final String busId;

  const DriverStudentListScreen({super.key, required this.busId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Eligible Students')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('student_status')
            .where('busId', isEqualTo: busId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No students assigned to this bus'),
            );
          }

          final students = snapshot.data!.docs;

          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final studentStatus =
                  students[index].data() as Map<String, dynamic>;
              final studentId = students[index].id;

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(studentStatus['parentId'])
                    .collection('children')
                    .doc(studentId)
                    .get(),
                builder: (context, childSnapshot) {
                  if (!childSnapshot.hasData) {
                    return const SizedBox();
                  }

                  if (!childSnapshot.data!.exists) {
                    return const SizedBox();
                  }

                  final childData =
                      childSnapshot.data!.data() as Map<String, dynamic>;

                  if (childData['subscriptionStatus'] != 'ACTIVE') {
                    return const SizedBox(); // hide inactive
                  }

                  return Card(
                    margin: const EdgeInsets.all(8),
                    child: ListTile(
                      leading: const Icon(Icons.person),
                      title: Text('$studentId - ${childData['studentName']}'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Subscription: ${childData['subscriptionStatus']}',
                            style: const TextStyle(color: Colors.green),
                          ),
                          Text('Status: ${studentStatus['status']}'),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
