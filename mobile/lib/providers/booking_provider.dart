import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/booking_model.dart';
import 'auth_provider.dart';

final bookingProvider = StateNotifierProvider<BookingNotifier, AsyncValue<List<Booking>>>((ref) {
  return BookingNotifier(ref.watch(apiServiceProvider));
});

class BookingNotifier extends StateNotifier<AsyncValue<List<Booking>>> {
  final ApiService _apiService;

  BookingNotifier(this._apiService) : super(const AsyncValue.loading()) {
    fetchAllBookings();
  }

  Future<void> fetchAllBookings() async {
    state = const AsyncValue.loading();
    try {
      final response = await _apiService.getAllBookings();
      final List data = response.data;
      final bookings = data.map((e) => Booking.fromJson(e)).toList();
      state = AsyncValue.data(bookings);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}
