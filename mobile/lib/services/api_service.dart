import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/api_constants.dart';

class ApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));

  ApiService() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('jwt_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        return handler.next(options);
      },
      onError: (e, handler) {
        return handler.next(e);
      },
    ));
  }

  // Auth
  Future<Response> login(String phone, String password) async {
    return await _dio.post(
      ApiConstants.oauthToken,
      data: {
        'grant_type': 'password',
        'username': phone,
        'password': password,
      },
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
  }

  Future<Response> register(String name, String phone, String password, String role) async {
    return await _dio.post(ApiConstants.register, data: {
      'name': name,
      'phone': phone,
      'password': password,
      'role': role,
    });
  }

  // Pelanggan - Vehicles
  Future<Response> getVehicles() => _dio.get(ApiConstants.vehicles);
  Future<Response> addVehicle(Map<String, dynamic> data) => _dio.post(ApiConstants.vehicles, data: data);
  Future<Response> updateVehicle(String id, Map<String, dynamic> data) => _dio.put('${ApiConstants.vehicles}$id', data: data);
  Future<Response> deleteVehicle(String id) => _dio.delete('${ApiConstants.vehicles}$id');

  // Pelanggan - Bookings
  Future<Response> getMyBookings() => _dio.get(ApiConstants.bookings);
  Future<Response> createBooking(Map<String, dynamic> data) => _dio.post(ApiConstants.bookings, data: data);
  Future<Response> getBookingDetail(String id) => _dio.get('${ApiConstants.bookings}$id');

  // Pelanggan - Service History & Reviews
  Future<Response> getServiceHistory() => _dio.get(ApiConstants.serviceHistory);
  Future<Response> addReview(Map<String, dynamic> data) => _dio.post(ApiConstants.reviews, data: data);

  // Mekanik
  Future<Response> getAllBookings() => _dio.get(ApiConstants.mekanikBookings);
  Future<Response> updateStatus(String bookingId, String status) => 
      _dio.put('${ApiConstants.mekanikBookings}$bookingId/status', data: {'status': status});
  Future<Response> createServiceRecord(Map<String, dynamic> data) => _dio.post(ApiConstants.mekanikServices, data: data);

  // Admin
  Future<Response> getAdminDashboard() => _dio.get(ApiConstants.adminDashboard);
  Future<Response> getAllUsers() => _dio.get(ApiConstants.adminUsers);
}
