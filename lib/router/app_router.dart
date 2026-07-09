import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/auth_provider.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import '../screens/owner_dashboard_screen.dart';

// Provider untuk Router agar bisa membaca perubahan AuthState
final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    // Redirect otomatis berdasarkan status login
    redirect: (context, state) {
      final isAuth = authState.isAuthenticated;
      final isGoingToLogin = state.matchedLocation == '/login';

      if (!isAuth && !isGoingToLogin) {
        return '/login'; // Belum login, paksa ke halaman login
      }
      
      if (isAuth && isGoingToLogin) {
        // Arahkan ke rute yang benar berdasarkan Role
        if (authState.role == 'Owner') {
          return '/owner-dashboard'; // Masuk ke Dashboard Owner
        } else {
          return '/'; // Masuk ke Kasir (HomeScreen)
        }
      }
      return null; // Biarkan sesuai rute yang diminta
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/owner-dashboard',
        builder: (context, state) => const OwnerDashboardScreen(),
      ),
    ],
  );
});