import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import '../models/user_model.dart';

final adminStatsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final apiService = ref.watch(apiServiceProvider);
  final response = await apiService.getAdminDashboard();
  return response.data['stats'];
});

final allUsersProvider = FutureProvider<List<User>>((ref) async {
  final apiService = ref.watch(apiServiceProvider);
  final response = await apiService.getAllUsers();
  final List data = response.data;
  return data.map((e) => User.fromJson(e)).toList();
});
