import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/floating_dock.dart';
import '../../../../services/notification_service.dart';
import '../../../auth/presentation/providers/auth_controller_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/passenger_providers.dart';
import 'passenger_tabs.dart';

class PassengerMainScreen extends ConsumerStatefulWidget {
  const PassengerMainScreen({super.key});

  @override
  ConsumerState<PassengerMainScreen> createState() =>
      _PassengerMainScreenState();
}

class _PassengerMainScreenState extends ConsumerState<PassengerMainScreen> {
  int _currentIndex = 0;
  bool _welcomeShown = false;

  // List of screens for the Passenger Dashboard
  final List<Widget> _screens = [
    const PassengerHomeScreen(),
    const PassengerSearchScreen(),
    const PassengerAlertsScreen(),
    const PassengerProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showWelcome());
  }

  void _showWelcome() {
    if (_welcomeShown) return;
    _welcomeShown = true;
    // Start bus alert monitoring
    ref.read(busAlertMonitorProvider.notifier).start();

    // Only show login notification/toast on actual login, not on app reopen
    if (!AuthController.justLoggedIn) return;
    AuthController.justLoggedIn = false;

    final user = ref.read(currentUserProvider);
    final name = user?.displayName ?? 'there';

    // Send push notification
    NotificationService().showLoginNotification(
      title: 'Login Successful',
      body: 'You have successfully logged in to your account.',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Hi $name, you have successfully logged in as a Passenger. '
                'You can now search buses, view routes, track buses live, and receive bus alerts.',
                style: const TextStyle(fontSize: 13),
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.successGreen,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // We use extendBody to allow the map/background to bleed underneath the floating dock
      extendBody: true,
      body: Stack(
        children: [
          // 1. The Main Content (Map, List, Profile, etc.)
          _screens[_currentIndex],
          
          // 2. The Floating Dock Navigation Positioned at the Bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingDock(
              selectedIndex: _currentIndex,
              items: [
                FloatingDockItem(
                  icon: Icons.map_rounded,
                  label: 'Map',
                  onTap: () => setState(() => _currentIndex = 0),
                ),
                FloatingDockItem(
                  icon: Icons.search_rounded,
                  label: 'Search',
                  onTap: () => setState(() => _currentIndex = 1),
                ),
                FloatingDockItem(
                  icon: Icons.notifications_rounded,
                  label: 'Alerts',
                  onTap: () => setState(() => _currentIndex = 2),
                ),
                FloatingDockItem(
                  icon: Icons.person_rounded,
                  label: 'Profile',
                  onTap: () => setState(() => _currentIndex = 3),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
