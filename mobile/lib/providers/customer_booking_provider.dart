import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/booking_model.dart';
import 'auth_provider.dart';

final customerBookingProvider = StateNotifierProvider<CustomerBookingNotifier, AsyncValue<List<Booking>>>((ref) {
  return CustomerBookingNotifier(ref.watch(apiServiceProvider));
});

class CustomerBookingNotifier extends StateNotifier<AsyncValue<List<Booking>>> {
  final ApiService _apiService;

  CustomerBookingNotifier(this._apiService) : super(const AsyncValue.loading()) {
    fetchMyBookings();
  }

  Future<void> fetchMyBookings() async {
    state = const AsyncValue.loading();
    try {
      final response = await _apiService.getMyBookings();
      final List data = response.data;
      final bookings = data.map((e) => Booking.fromJson(e)).toList();
      state = AsyncValue.data(bookings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<bool> createBooking(String vehicleId, DateTime date, String type, String location) async {
    try {
      await _apiService.createBooking({
        'vehicle_id': vehicleId,
        'service_date': date.toUtc().toIso8601String(),
        'service_type': type,
        'location': location,
      });
      fetchMyBookings();
      return true;
    } catch (e) {
      if (e is DioException && e.response != null) {
        state = AsyncValue.error(e.response?.data['error'] ?? e.toString(), StackTrace.current);
      } else {
        state = AsyncValue.error(e.toString(), StackTrace.current);
      }
      return false;
    }
  }
}
