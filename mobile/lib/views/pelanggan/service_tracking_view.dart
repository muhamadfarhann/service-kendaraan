import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/customer_booking_provider.dart';

class ServiceTrackingView extends ConsumerWidget {
  const ServiceTrackingView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(customerBookingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Status Servis"),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: bookingsAsync.when(
        data: (bookings) {
          final activeBookings = bookings.where((b) => b.status != "Selesai").toList();
          if (activeBookings.isEmpty) {
            return const Center(child: Text("Tidak ada servis yang sedang berjalan"));
          }
          return RefreshIndicator(
            onRefresh: () => ref.read(customerBookingProvider.notifier).fetchMyBookings(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: activeBookings.length,
              itemBuilder: (context, index) {
                final b = activeBookings[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("${b.vehicle.brand} ${b.vehicle.type}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                        const SizedBox(height: 8),
                        Text("Plat Nomor: ${b.vehicle.plateNumber}"),
                        Text("Jenis: ${b.serviceType}"),
                        const Divider(height: 32),
                        Row(
                          children: [
                            const Icon(Icons.info_outline, color: Colors.orange),
                            const SizedBox(width: 8),
                            const Text("Status Saat Ini: ", style: TextStyle(fontWeight: FontWeight.bold)),
                            Text(b.status, style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildProgressBar(b.status),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Error: $e")),
      ),
    );
  }

  Widget _buildProgressBar(String status) {
    double progress = 0.25;
    if (status == "Pemeriksaan Awal") progress = 0.5;
    if (status == "Sedang Dikerjakan") progress = 0.75;
    if (status == "Selesai") progress = 1.0;

    return Column(
      children: [
        LinearProgressIndicator(value: progress, backgroundColor: Colors.grey[200], minHeight: 8),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text("Antrian", style: TextStyle(fontSize: 10)),
            Text("Pemeriksaan", style: TextStyle(fontSize: 10)),
            Text("Dikerjakan", style: TextStyle(fontSize: 10)),
            Text("Selesai", style: TextStyle(fontSize: 10)),
          ],
        )
      ],
    );
  }
}
