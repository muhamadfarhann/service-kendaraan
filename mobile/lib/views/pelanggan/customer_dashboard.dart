import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../core/utils/app_routes.dart';

class CustomerDashboard extends ConsumerWidget {
  const CustomerDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Service Kendaraan"),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => ref.read(authProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: GridView.count(
        padding: const EdgeInsets.all(24),
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        children: [
          _buildMenuCard(
            context,
            "Kendaraan Saya",
            Icons.directions_car,
            Colors.blue,
            () => Navigator.pushNamed(context, AppRoutes.vehicleList),
          ),
          _buildMenuCard(
            context,
            "Booking Servis",
            Icons.calendar_month,
            Colors.orange,
            () => Navigator.pushNamed(context, AppRoutes.bookingForm),
          ),
          _buildMenuCard(
            context,
            "Riwayat Servis",
            Icons.history,
            Colors.green,
            () => Navigator.pushNamed(context, AppRoutes.serviceHistory),
          ),
          _buildMenuCard(
            context,
            "Status Servis",
            Icons.track_changes,
            Colors.red,
            () => Navigator.pushNamed(context, AppRoutes.serviceTracking),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: color),
            const SizedBox(height: 8),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
