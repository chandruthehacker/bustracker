import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';
import '../../features/auth/domain/entities/user.dart';
import '../../features/auth/presentation/screens/smart_login_screen.dart';
import '../../features/auth/presentation/screens/passenger_registration_screen.dart';
import '../../features/auth/presentation/screens/driver_registration_screen.dart';
import '../../features/auth/presentation/screens/complete_profile_screen.dart';
import '../../features/passenger/presentation/screens/passenger_main_screen.dart';
import '../../features/passenger/presentation/screens/view_all_buses_screen.dart';
import '../../features/driver/presentation/screens/driver_main_screen.dart';
import '../../features/driver/presentation/screens/create_route_screen.dart';
import '../../features/passenger/presentation/screens/bus_tracking_screen.dart';
import '../../features/admin/presentation/screens/admin_main_screen.dart';

// ─── Splash Screen ────────────────────────────────────────────────────────────
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _timedOut = false;

  @override
  void initState() {
    super.initState();
    // Safety timeout: if splash stays for > 8 seconds, force redirect to login
    Future.delayed(const Duration(seconds: 8), () {
      if (mounted && !_timedOut) {
        setState(() => _timedOut = true);
        // Force a refresh on the auth notifier to trigger redirect re-evaluation
        ref.invalidate(authStateProvider);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.directions_bus_filled,
              size: 64,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              _timedOut ? 'Taking longer than expected...' : 'Loading...',
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Auth Notifier: bridges Riverpod → GoRouter refreshListenable ─────────────
// GoRouter needs a Listenable to know when to re-run redirect.
// This class listens to authStateProvider and notifies GoRouter on change.
class AuthRouterNotifier extends ChangeNotifier {
  AuthRouterNotifier(this._ref) {
    _ref.listen<AsyncValue<UserEntity?>>(authStateProvider, (prev, next) {
      notifyListeners();
    });
  }

  final Ref _ref;

  AsyncValue<UserEntity?> get authState => _ref.read(authStateProvider);
}

final authRouterNotifierProvider = Provider<AuthRouterNotifier>((ref) {
  return AuthRouterNotifier(ref);
});

// ─── Router Provider ──────────────────────────────────────────────────────────
final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.watch(authRouterNotifierProvider);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: authNotifier, // Re-run redirect whenever auth changes
    redirect: (context, state) {
      final authState = authNotifier.authState;
      final loc = state.matchedLocation;
      final isOnSplash = loc == '/';

      // Still loading → only keep user on splash if they're already there.
      // Never yank them back to splash from login/other screens — that
      // destroys text-field focus and hides the keyboard.
      if (authState.isLoading && !authState.hasError) {
        return isOnSplash ? null : null; // stay wherever they are
      }

      // Auth error → redirect to login so user isn't stuck on splash
      if (authState.hasError) {
        if (isOnSplash) return '/login';
        return null;
      }

      final user = authState.value;
      final isAuth = user != null;

      final isOnLogin = loc == '/login';
      final isOnRegister =
          loc == '/register-passenger' || loc == '/register-driver';
      final isOnCompleteProfile = loc == '/complete-profile';

      // Not authenticated → send to login (unless already heading there)
      if (!isAuth && !isOnLogin && !isOnRegister) return '/login';

      // Authenticated but on splash or login → send to role-specific home
      if (isAuth && (isOnSplash || isOnLogin)) {
        // Check if driver needs to complete profile (missing vehicle info)
        if (user.role == UserRole.driver &&
            user.vehicleId == null &&
            !isOnCompleteProfile) {
          return '/complete-profile';
        }
        // Check if any user is missing required display name
        if ((user.displayName == null || user.displayName!.isEmpty) &&
            !isOnCompleteProfile) {
          return '/complete-profile';
        }
        return _homePathForUser(user);
      }

      return null; // No redirect needed
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: '/login',
        builder: (context, state) => const SmartLoginScreen(),
      ),
      GoRoute(
        path: '/register-passenger',
        builder: (context, state) {
          final email = state.extra as String? ?? '';
          return PassengerRegistrationScreen(email: email);
        },
      ),
      GoRoute(
        path: '/register-driver',
        builder: (context, state) {
          final email = state.extra as String? ?? '';
          return DriverRegistrationScreen(email: email);
        },
      ),
      GoRoute(
        path: '/complete-profile',
        builder: (context, state) => const CompleteProfileScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const PassengerMainScreen(),
      ),
      GoRoute(
        path: '/view-all-buses',
        builder: (context, state) => const ViewAllBusesScreen(),
      ),
      GoRoute(
        path: '/track-bus/:vehicleId',
        builder: (context, state) {
          final vehicleId = state.pathParameters['vehicleId']!;
          return BusTrackingScreen(vehicleId: vehicleId);
        },
      ),
      GoRoute(
        path: '/driver-home',
        builder: (context, state) => const DriverMainScreen(),
      ),
      GoRoute(
        path: '/create-route',
        builder: (context, state) {
          final existingRoute = state.extra;
          return CreateRouteScreen(existingRoute: existingRoute);
        },
      ),
      GoRoute(
        path: '/admin-home',
        builder: (context, state) => const AdminMainScreen(),
      ),
      GoRoute(
        path: '/pending-approval',
        builder: (context, state) => const _PendingApprovalScreen(),
      ),
    ],
  );
});

/// Decide the home path based on user role and approval status
String _homePathForUser(UserEntity user) {
  switch (user.role) {
    case UserRole.admin:
      return '/admin-home';
    case UserRole.driver:
      if (user.approvalStatus == 'approved') return '/driver-home';
      return '/pending-approval';
    case UserRole.passenger:
      return '/home';
  }
}

// ─── Pending Approval Screen ──────────────────────────────────────────────────
class _PendingApprovalScreen extends StatelessWidget {
  const _PendingApprovalScreen();

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.hourglass_empty,
                    size: 64, color: primaryColor.withValues(alpha: 0.6)),
                const SizedBox(height: 24),
                const Text(
                  'Approval Pending',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Your driver registration is under review.\n'
                  'An admin will approve your account shortly.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white54, fontSize: 14),
                ),
                const SizedBox(height: 32),
                Consumer(
                  builder: (context, ref, _) {
                    return OutlinedButton.icon(
                      onPressed: () {
                        ref.read(authRepositoryProvider).signOut();
                      },
                      icon: const Icon(Icons.logout, color: Colors.white54),
                      label: const Text('Sign Out',
                          style: TextStyle(color: Colors.white54)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white24),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
