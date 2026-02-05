import 'package:flutter/material.dart';
import '../../views/admin/admin_dashboard.dart';
import '../../views/auth/login_view.dart';
import '../../views/auth/register_view.dart';
import '../../views/mekanik/mechanic_dashboard.dart';
import '../../views/pelanggan/booking_form_view.dart';
import '../../views/pelanggan/customer_dashboard.dart';
import '../../views/pelanggan/service_history_view.dart';
import '../../views/pelanggan/service_tracking_view.dart';
import '../../views/pelanggan/vehicle_list_view.dart';

class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String customerDashboard = '/customer-dashboard';
  static const String vehicleList = '/vehicles';
  static const String bookingForm = '/booking-form';
  static const String serviceHistory = '/service-history';
  static const String serviceTracking = '/service-tracking';
  static const String mechanicDashboard = '/mechanic-dashboard';
  static const String adminDashboard = '/admin-dashboard';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginView());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterView());
      case customerDashboard:
        return MaterialPageRoute(builder: (_) => const CustomerDashboard());
      case vehicleList:
        return MaterialPageRoute(builder: (_) => const VehicleListView());
      case bookingForm:
        return MaterialPageRoute(builder: (_) => const BookingFormView());
      case serviceHistory:
        return MaterialPageRoute(builder: (_) => const ServiceHistoryView());
      case serviceTracking:
        return MaterialPageRoute(builder: (_) => const ServiceTrackingView());
      case mechanicDashboard:
        return MaterialPageRoute(builder: (_) => const MechanicDashboard());
      case adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboard());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
