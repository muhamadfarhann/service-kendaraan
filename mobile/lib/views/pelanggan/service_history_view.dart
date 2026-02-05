import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../models/service_record_model.dart';
import 'package:intl/intl.dart';

final serviceHistoryProvider = FutureProvider<List<ServiceRecord>>((ref) async {
  final apiService = ref.watch(apiServiceProvider);
  final response = await apiService.getServiceHistory();
  final List data = response.data;
  return data.map((e) => ServiceRecord.fromJson(e)).toList();
});

class ServiceHistoryView extends ConsumerWidget {
  const ServiceHistoryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(serviceHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Riwayat Servis"),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
      ),
      body: historyAsync.when(
        data: (records) {
          if (records.isEmpty) {
            return const Center(child: Text("Belum ada riwayat servis"));
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(serviceHistoryProvider.future),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: records.length,
              itemBuilder: (context, index) {
                final r = records[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ExpansionTile(
                    leading: const Icon(Icons.history, color: Colors.green),
                    title: Text(DateFormat('dd MMM yyyy').format(r.createdAt), style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("Total: Rp ${r.totalCost.toInt()}"),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("Rincian Pekerjaan:", style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            ...r.items.map((item) => Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text("${item.itemName} x${item.quantity}"),
                                Text("Rp ${item.price.toInt()}"),
                              ],
                            )),
                            const Divider(),
                            Text("Catatan: ${r.notes}"),
                          ],
                        ),
                      )
                    ],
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
}
