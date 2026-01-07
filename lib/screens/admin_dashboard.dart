import 'package:flutter/material.dart';

import 'app_bar_with_logout.dart';
import 'admin_bus_list_screen.dart';
// (Later you can add route, payment, parent screens here)

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBarWithLogout(title: 'Admin Dashboard'),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          children: [
            _AdminServiceTile(
              icon: Icons.directions_bus,
              label: 'Manage Buses',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminBusListScreen(),
                  ),
                );
              },
            ),
            _AdminServiceTile(
              icon: Icons.route,
              label: 'Manage Routes',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Route module coming next')),
                );
              },
            ),
            _AdminServiceTile(
              icon: Icons.people,
              label: 'Parents',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Parent list coming next')),
                );
              },
            ),
            _AdminServiceTile(
              icon: Icons.school,
              label: 'Students',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Student list coming next')),
                );
              },
            ),
            _AdminServiceTile(
              icon: Icons.payments,
              label: 'Payments',
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Payment reports coming next')),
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
// ADMIN TILE WIDGET
// =========================
class _AdminServiceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _AdminServiceTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 42, color: Colors.blue),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
