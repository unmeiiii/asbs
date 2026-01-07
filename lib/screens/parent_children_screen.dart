import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'child_detail_screen.dart';

class ParentChildrenScreen extends StatelessWidget {
  const ParentChildrenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final parentId = FirebaseAuth.instance.currentUser!.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(parentId)
          .collection('children')
          .orderBy('createdAt')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('No children added yet'));
        }

        return ListView(
          padding: const EdgeInsets.all(12),
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            final expired = data['subscriptionExpiry'] == null ||
                data['subscriptionExpiry']
                    .toDate()
                    .isBefore(DateTime.now());

            return Card(
              color: expired ? Colors.red.shade50 : null,
              child: ListTile(
                title: Text(
                  '${doc.id} - ${data['studentName']}',
                  style: TextStyle(
                    decoration:
                    expired ? TextDecoration.lineThrough : null,
                    color: expired ? Colors.red : null,
                  ),
                ),
                subtitle: Text('Bus: ${data['busId']}'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChildDetailScreen(
                        parentId: parentId,
                        studentId: doc.id,
                        childData: data,
                      ),
                    ),
                  );
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
