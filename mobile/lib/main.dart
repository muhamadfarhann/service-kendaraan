import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mobile/views/admin/admin_dashboard.dart';
import 'package:mobile/views/auth/login_view.dart';
import 'package:mobile/views/mekanik/mechanic_dashboard.dart';
import 'package:mobile/views/pelanggan/customer_dashboard.dart';
import 'providers/auth_provider.dart';
import 'core/utils/app_routes.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return MaterialApp(
      title: 'Service Kendaraan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primarySwatch: Colors.blue,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      onGenerateRoute: AppRoutes.generateRoute,
      home: authState.token == null
          ? const LoginView()
          : _getDashboard(authState.role),
    );
  }

  Widget _getDashboard(String? role) {
    switch (role) {
      case 'pelanggan':
        return const CustomerDashboard();
      case 'mekanik':
        return const MechanicDashboard();
      case 'admin':
        return const AdminDashboard();
      default:
        return const LoginView();
    }
  }
}
