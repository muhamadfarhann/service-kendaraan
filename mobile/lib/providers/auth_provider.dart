import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../services/api_service.dart';

final apiServiceProvider = Provider((ref) => ApiService());

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(apiServiceProvider));
});

class AuthState {
  final bool isLoading;
  final String? error;
  final String? token;
  final String? role;

  AuthState({this.isLoading = false, this.error, this.token, this.role});

  AuthState copyWith({bool? isLoading, String? error, String? token, String? role}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      token: token ?? this.token,
      role: role ?? this.role,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiService _apiService;

  AuthNotifier(this._apiService) : super(AuthState()) {
    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwt_token');
    if (token != null && !JwtDecoder.isExpired(token)) {
      final decodedToken = JwtDecoder.decode(token);
      state = state.copyWith(token: token, role: decodedToken['role']);
    }
  }

  Future<bool> login(String phone, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await _apiService.login(phone, password);
      final token = response.data['access_token'];
      final decodedToken = JwtDecoder.decode(token);
      final role = decodedToken['role'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', token);

      state = state.copyWith(isLoading: false, token: token, role: role);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> register(String name, String phone, String password, String role) async {
    state = state.copyWith(isLoading: true);
    try {
      await _apiService.register(name, phone, password, role);
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    state = AuthState();
    // Reset other providers will be handled by the fact that they watch apiServiceProvider
    // and we can manually reset them if needed or let the app rebuild.
  }
}
