import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'parent_payment_screen.dart';

class ChildDetailScreen extends StatelessWidget {
  final String parentId;
  final String studentId;
  final Map<String, dynamic> childData;

  const ChildDetailScreen({
    super.key,
    required this.parentId,
    required this.studentId,
    required this.childData,
  });

  bool isActive(Timestamp? expiry) {
    if (expiry == null) return false;
    return expiry.toDate().isAfter(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final Timestamp? expiry = childData['subscriptionExpiry'];
    final bool active = isActive(expiry);

    return Scaffold(
      appBar: AppBar(title: const Text('Child Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =========================
            // CHILD SUMMARY
            // =========================
            Card(
              color: active ? Colors.green.shade50 : Colors.red.shade50,
              child: ListTile(
                title: Text(
                  childData['studentName'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Student ID: $studentId'),
                    Text('Bus ID: ${childData['busId']}'),
                    const SizedBox(height: 4),
                    Text(
                      active ? 'Subscription: ACTIVE' : 'Subscription: INACTIVE',
                      style: TextStyle(
                        color: active ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // =========================
            // SUBSCRIPTION INFO
            // =========================
            const Text(
              'Subscription Info',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(Icons.calendar_today, size: 16),
                const SizedBox(width: 8),
                Text(
                  expiry == null
                      ? 'No active subscription'
                      : 'Expiry Date: ${expiry.toDate()}',
                ),
              ],
            ),

            const SizedBox(height: 16),

            // =========================
            // PAYMENT BUTTON
            // =========================
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.payment),
                label: const Text('Make / Renew Payment (RM 50)'),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ParentPaymentScreen(
                        parentId: parentId,
                        studentId: studentId,
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 24),

            // =========================
            // PAYMENT HISTORY
            // =========================
            const Text(
              'Payment History',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(parentId)
                  .collection('children')
                  .doc(studentId)
                  .collection('payments')
                  .orderBy('paidAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('No payment records found'),
                  );
                }

                return Column(
                  children: snapshot.data!.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final Timestamp paidAt = data['paidAt'];

                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.receipt_long),
                        title: Text('RM ${data['amount']}'),
                        subtitle: Text(
                          'Method: ${data['method']}\n'
                              'Paid on: ${paidAt.toDate()}',
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
