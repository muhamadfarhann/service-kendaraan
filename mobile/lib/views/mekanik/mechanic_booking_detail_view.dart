import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/booking_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/booking_model.dart';
import '../../core/utils/snackbar_utils.dart';

class MechanicBookingDetailView extends ConsumerStatefulWidget {
  final Booking booking;
  const MechanicBookingDetailView({super.key, required this.booking});

  @override
  ConsumerState<MechanicBookingDetailView> createState() => _MechanicBookingDetailViewState();
}

class _MechanicBookingDetailViewState extends ConsumerState<MechanicBookingDetailView> {
  final _notesController = TextEditingController();
  final List<Map<String, dynamic>> _items = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detail Pengerjaan")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildInfoCard(),
            const SizedBox(height: 24),
            const Text("Update Status", style: TextStyle(fontWeight: FontWeight.bold)),
            _buildStatusButtons(),
            const SizedBox(height: 24),
            const Text("Input Suku Cadang", style: TextStyle(fontWeight: FontWeight.bold)),
            _buildItemInput(),
            const SizedBox(height: 24),
            TextField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: "Catatan Mekanik", border: OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _submitServiceRecord,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text("Selesaikan Servis & Simpan"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Kendaraan: ${widget.booking.vehicle.brand} ${widget.booking.vehicle.type}", style: const TextStyle(fontWeight: FontWeight.bold)),
            Text("Plat Nomor: ${widget.booking.vehicle.plateNumber}"),
            Text("Jenis Servis: ${widget.booking.serviceType}"),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusButtons() {
    final statuses = ["Pemeriksaan Awal", "Sedang Dikerjakan"];
    return Wrap(
      spacing: 8,
      children: statuses.map((status) => ActionChip(
        label: Text(status),
        onPressed: () async {
          final success = await _updateStatus(status);
          if (success && mounted) SnackBarUtils.showSuccess(context, "Status diperbarui");
        },
      )).toList(),
    );
  }

  Future<bool> _updateStatus(String status) async {
    try {
      await ref.read(apiServiceProvider).updateStatus(widget.booking.id, status);
      ref.read(bookingProvider.notifier).fetchAllBookings();
      return true;
    } catch (e) {
      return false;
    }
  }

  Widget _buildItemInput() {
    return Column(
      children: [
        ..._items.asMap().entries.map((entry) => ListTile(
          title: Text(entry.value['item_name']),
          subtitle: Text("x${entry.value['quantity']} - Rp ${entry.value['price']}"),
          trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => setState(() => _items.removeAt(entry.key))),
        )),
        ElevatedButton.icon(
          onPressed: _showAddItemDialog,
          icon: const Icon(Icons.add),
          label: const Text("Tambah Suku Cadang"),
        ),
      ],
    );
  }

  void _showAddItemDialog() {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Tambah Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nama Item")),
            TextField(controller: qtyCtrl, decoration: const InputDecoration(labelText: "Jumlah"), keyboardType: TextInputType.number),
            TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: "Harga Satuan"), keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _items.add({
                  'item_name': nameCtrl.text,
                  'quantity': int.parse(qtyCtrl.text),
                  'price': double.parse(priceCtrl.text),
                });
              });
              Navigator.pop(context);
            },
            child: const Text("Tambah"),
          ),
        ],
      ),
    );
  }

  void _submitServiceRecord() async {
    double total = 0;
    for (var item in _items) {
      total += (item['quantity'] as int) * (item['price'] as double);
    }

    try {
      await ref.read(apiServiceProvider).createServiceRecord({
        'booking_id': widget.booking.id,
        'total_cost': total,
        'notes': _notesController.text,
        'items': _items,
      });
      if (mounted) {
        SnackBarUtils.showSuccess(context, "Data servis berhasil disimpan");
        Navigator.pop(context);
        ref.read(bookingProvider.notifier).fetchAllBookings();
      }
    } catch (e) {
      if (mounted) SnackBarUtils.showError(context, "Gagal menyimpan data servis");
    }
  }
}
