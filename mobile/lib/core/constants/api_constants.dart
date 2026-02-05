class ApiConstants {
  static const String baseUrl = "http://192.168.101.9:8080"; // Untuk Emulator Android ke localhost
  static const String oauthToken = "/oauth/token";
  static const String register = "/auth/register";
  
  // Pelanggan
  static const String vehicles = "/pelanggan/vehicles/";
  static const String bookings = "/pelanggan/bookings/";
  static const String serviceHistory = "/pelanggan/services/history";
  static const String reviews = "/pelanggan/reviews/";
  
  // Mekanik
  static const String mekanikBookings = "/mekanik/bookings/";
  static const String mekanikServices = "/mekanik/services";
  
  // Admin
  static const String adminDashboard = "/admin/dashboard";
  static const String adminUsers = "/admin/users";
}
