import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import 'mechanic_booking_detail_view.dart';

class MechanicDashboard extends ConsumerWidget {
  const MechanicDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsAsync = ref.watch(bookingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Pekerjaan"),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: () => ref.read(authProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(bookingProvider.notifier).fetchAllBookings(),
        child: bookingsAsync.when(
          data: (bookings) {
            if (bookings.isEmpty) {
              return const Center(child: Text("Belum ada antrian servis"));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: bookings.length,
              itemBuilder: (context, index) {
                final booking = bookings[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.build)),
                    title: Text("${booking.vehicle.brand} ${booking.vehicle.type}"),
                    subtitle: Text("${booking.vehicle.plateNumber}\nStatus: ${booking.status}"),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => MechanicBookingDetailView(booking: booking),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, _) => Center(child: Text("Error: $err")),
        ),
      ),
    );
  }
}
