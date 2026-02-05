import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/vehicle_model.dart';
import 'auth_provider.dart';

final vehicleProvider = StateNotifierProvider<VehicleNotifier, AsyncValue<List<Vehicle>>>((ref) {
  return VehicleNotifier(ref.watch(apiServiceProvider));
});

class VehicleNotifier extends StateNotifier<AsyncValue<List<Vehicle>>> {
  final ApiService _apiService;

  VehicleNotifier(this._apiService) : super(const AsyncValue.loading()) {
    fetchVehicles();
  }

  Future<void> fetchVehicles() async {
    state = const AsyncValue.loading();
    try {
      final response = await _apiService.getVehicles();
      final List data = response.data;
      final vehicles = data.map((e) => Vehicle.fromJson(e)).toList();
      state = AsyncValue.data(vehicles);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<bool> addVehicle(String brand, String type, int year, String plate, int km) async {
    try {
      await _apiService.addVehicle({
        'brand': brand,
        'type': type,
        'year': year,
        'plate_number': plate,
        'last_km': km,
      });
      fetchVehicles();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteVehicle(String id) async {
    try {
      await _apiService.deleteVehicle(id);
      fetchVehicles();
      return true;
    } catch (e) {
      return false;
    }
  }
}
