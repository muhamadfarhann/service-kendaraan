import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/vehicle_provider.dart';
import '../../providers/customer_booking_provider.dart';
import '../../core/utils/snackbar_utils.dart';
import 'package:intl/intl.dart';

class BookingFormView extends ConsumerStatefulWidget {
  const BookingFormView({super.key});

  @override
  ConsumerState<BookingFormView> createState() => _BookingFormViewState();
}

class _BookingFormViewState extends ConsumerState<BookingFormView> {
  String? _selectedVehicleId;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  final _typeController = TextEditingController();
  final _locationController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final vehicleAsync = ref.watch(vehicleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Booking Jadwal Servis"),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Pilih Kendaraan", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            vehicleAsync.when(
              data: (vehicles) => DropdownButtonFormField<String>(
                value: _selectedVehicleId,
                items: vehicles.map((v) => DropdownMenuItem(
                  value: v.id,
                  child: Text("${v.brand} ${v.type} (${v.plateNumber})"),
                )).toList(),
                onChanged: (val) => setState(() => _selectedVehicleId = val),
                decoration: const InputDecoration(border: OutlineInputBorder()),
              ),
              loading: () => const LinearProgressIndicator(),
              error: (e, _) => Text("Error: $e"),
            ),
            const SizedBox(height: 24),
            const Text("Pilih Tanggal & Waktu", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (date != null && mounted) {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(_selectedDate),
                  );
                  if (time != null) {
                    setState(() {
                      _selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                    });
                  }
                }
              },
              icon: const Icon(Icons.calendar_today),
              label: Text(DateFormat('dd MMMM yyyy, HH:mm').format(_selectedDate)),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _typeController,
              decoration: const InputDecoration(
                labelText: "Jenis Servis",
                hintText: "Contoh: Service Rutin, Ganti Ban",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _locationController,
              decoration: const InputDecoration(
                labelText: "Lokasi Bengkel",
                hintText: "Contoh: Bengkel Pusat",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () async {
                if (_selectedVehicleId == null) {
                  SnackBarUtils.showError(context, "Pilih kendaraan terlebih dahulu");
                  return;
                }
                if (_typeController.text.isEmpty) {
                  SnackBarUtils.showError(context, "Jenis servis harus diisi");
                  return;
                }
                if (_locationController.text.isEmpty) {
                  SnackBarUtils.showError(context, "Lokasi bengkel harus diisi");
                  return;
                }
                
                final success = await ref.read(customerBookingProvider.notifier).createBooking(
                      _selectedVehicleId!,
                      _selectedDate,
                      _typeController.text,
                      _locationController.text,
                    );
                if (success && context.mounted) {
                  Navigator.pop(context);
                  SnackBarUtils.showSuccess(context, "Booking berhasil dibuat");
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue[800],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text("Konfirmasi Booking"),
            ),
          ],
        ),
      ),
    );
  }
}
