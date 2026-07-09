import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart'; 
import '../services/api_service.dart';

class AuthState {
  final bool isAuthenticated;
  final String? role;
  final String? userName;

  AuthState({this.isAuthenticated = false, this.role, this.userName});
}

// Provider untuk API Service
final apiProvider = Provider<ApiService>((ref) => ApiService());

// PERBAIKAN: Menggunakan Notifier (Standar Riverpod Terbaru)
class AuthNotifier extends Notifier<AuthState> {
  
  @override
  AuthState build() {
    // Fungsi ini otomatis berjalan saat AuthNotifier dipanggil pertama kali
    _checkLoginStatus();
    // Berikan state awal (default: belum login)
    return AuthState();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final role = prefs.getString('role');
    final name = prefs.getString('name');

    if (token != null) {
      // Mengubah state
      state = AuthState(isAuthenticated: true, role: role, userName: name);
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      // Sangat mudah: kita bisa langsung menggunakan ref.read di dalam Notifier!
      final apiService = ref.read(apiProvider);
      
      final Response<dynamic> response = await apiService.client.post('/login', data: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = response.data as Map<String, dynamic>;
        final prefs = await SharedPreferences.getInstance();
        
        await prefs.setString('token', data['token'].toString());
        
        final userData = data['user'] as Map<String, dynamic>;
        await prefs.setString('role', userData['role'].toString());
        await prefs.setString('name', userData['name'].toString());

        state = AuthState(
          isAuthenticated: true, 
          role: userData['role'].toString(), 
          userName: userData['name'].toString()
        );
        return true;
      }
      return false;
    } catch (e) {
      print("Error Login: $e");
      return false;
    }
  }

  Future<void> logout() async {
    try {
      final apiService = ref.read(apiProvider);
      await apiService.client.post('/logout');
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    state = AuthState(isAuthenticated: false);
  }
}

// PERBAIKAN: Menggunakan NotifierProvider (Standar Riverpod Terbaru)
final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});