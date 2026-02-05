import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/vehicle_provider.dart';
import '../../core/utils/snackbar_utils.dart';

class VehicleListView extends ConsumerWidget {
  const VehicleListView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicleAsync = ref.watch(vehicleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Kendaraan Saya"),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: vehicleAsync.when(
        data: (vehicles) {
          if (vehicles.isEmpty) {
            return const Center(child: Text("Belum ada kendaraan terdaftar"));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: vehicles.length,
            itemBuilder: (context, index) {
              final v = vehicles[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: ListTile(
                  leading: const Icon(Icons.directions_car, size: 40, color: Colors.blue),
                  title: Text("${v.brand} ${v.type}", style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("Plat: ${v.plateNumber}\nKM Terakhir: ${v.lastKM}"),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () async {
                      final success = await ref.read(vehicleProvider.notifier).deleteVehicle(v.id);
                      if (success && context.mounted) {
                        SnackBarUtils.showSuccess(context, "Kendaraan dihapus");
                      }
                    },
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text("Error: $e")),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddVehicleDialog(context, ref),
        backgroundColor: Colors.blue[800],
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAddVehicleDialog(BuildContext context, WidgetRef ref) {
    final brandCtrl = TextEditingController();
    final typeCtrl = TextEditingController();
    final yearCtrl = TextEditingController();
    final plateCtrl = TextEditingController();
    final kmCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Tambah Kendaraan"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: brandCtrl, decoration: const InputDecoration(labelText: "Merek (Contoh: Honda)")),
              TextField(controller: typeCtrl, decoration: const InputDecoration(labelText: "Tipe (Contoh: Vario 160)")),
              TextField(controller: yearCtrl, decoration: const InputDecoration(labelText: "Tahun"), keyboardType: TextInputType.number),
              TextField(controller: plateCtrl, decoration: const InputDecoration(labelText: "Nomor Polisi")),
              TextField(controller: kmCtrl, decoration: const InputDecoration(labelText: "KM Terakhir"), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () async {
              final success = await ref.read(vehicleProvider.notifier).addVehicle(
                    brandCtrl.text,
                    typeCtrl.text,
                    int.parse(yearCtrl.text),
                    plateCtrl.text,
                    int.parse(kmCtrl.text),
                  );
              if (success && context.mounted) {
                Navigator.pop(context);
                SnackBarUtils.showSuccess(context, "Kendaraan berhasil ditambahkan");
              }
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }
}
