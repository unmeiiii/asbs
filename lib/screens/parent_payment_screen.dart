import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ParentPaymentScreen extends StatefulWidget {
  final String parentId;
  final String studentId;

  const ParentPaymentScreen({
    super.key,
    required this.parentId,
    required this.studentId,
  });

  @override
  State<ParentPaymentScreen> createState() => _ParentPaymentScreenState();
}

class _ParentPaymentScreenState extends State<ParentPaymentScreen> {
  String selectedMethod = 'QR';
  bool isProcessing = false;

  static const int subscriptionAmount = 50;

  Future<void> processPayment() async {
    if (isProcessing) return;
    setState(() => isProcessing = true);

    try {
      final childRef = FirebaseFirestore.instance
          .collection('users')
          .doc(widget.parentId)
          .collection('children')
          .doc(widget.studentId);

      final DateTime now = DateTime.now();
      final DateTime expiryDate = now.add(const Duration(days: 30));

      final Timestamp paidAt = Timestamp.fromDate(now);
      final Timestamp expiry = Timestamp.fromDate(expiryDate);

      // =========================
      // SAVE PAYMENT RECORD (FIXED)
      // =========================
      await childRef.collection('payments').add({
        'amount': subscriptionAmount,
        'method': selectedMethod,
        'paidAt': paidAt,
        'expiryDate': expiry, // ✅ IMPORTANT
        'status': 'PAID',     // ✅ IMPORTANT
      });

      // =========================
      // UPDATE CHILD SUBSCRIPTION
      // =========================
      await childRef.update({
        'subscriptionStatus': 'ACTIVE',
        'subscriptionExpiry': expiry,
        'lastPaymentDate': paidAt,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment successful')),
      );

      Navigator.pop(context);
    } catch (e) {
      setState(() => isProcessing = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subscription Payment')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Monthly Subscription',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('RM 50 / month'),

            const SizedBox(height: 24),

            const Text(
              'Select Payment Method',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            RadioListTile(
              value: 'QR',
              groupValue: selectedMethod,
              title: const Text('QR Payment'),
              onChanged: (v) => setState(() => selectedMethod = v!),
            ),
            RadioListTile(
              value: 'Debit / Credit Card',
              groupValue: selectedMethod,
              title: const Text('Debit / Credit Card'),
              onChanged: (v) => setState(() => selectedMethod = v!),
            ),
            RadioListTile(
              value: 'FPX',
              groupValue: selectedMethod,
              title: const Text('FPX Online Banking'),
              onChanged: (v) => setState(() => selectedMethod = v!),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isProcessing ? null : processPayment,
                child: isProcessing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Pay RM 50'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
