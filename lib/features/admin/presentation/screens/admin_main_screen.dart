import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/floating_dock.dart';
import '../../../../services/notification_service.dart';
import '../../../auth/presentation/providers/auth_controller_provider.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import 'admin_tabs.dart';

class AdminMainScreen extends ConsumerStatefulWidget {
  const AdminMainScreen({super.key});

  @override
  ConsumerState<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends ConsumerState<AdminMainScreen> {
  int _currentIndex = 0;
  bool _welcomeShown = false;

  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _screens.addAll([
      AdminDashboardScreen(onNavigateTab: (i) => setState(() => _currentIndex = i)),
      const AdminApprovalsScreen(),
      const AdminUsersScreen(),
      const AdminProfileScreen(),
    ]);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showWelcome());
  }

  void _showWelcome() {
    if (_welcomeShown) return;
    _welcomeShown = true;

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
                'Hi $name, you have successfully logged in as an Admin. '
                'You can manage users, approve drivers, monitor vehicles, and view system analytics.',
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
      extendBody: true,
      body: Stack(
        children: [
          _screens[_currentIndex],
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingDock(
              selectedIndex: _currentIndex,
              items: [
                FloatingDockItem(
                  icon: Icons.dashboard_rounded,
                  label: 'Dashboard',
                  onTap: () => setState(() => _currentIndex = 0),
                ),
                FloatingDockItem(
                  icon: Icons.how_to_reg_rounded,
                  label: 'Approvals',
                  onTap: () => setState(() => _currentIndex = 1),
                ),
                FloatingDockItem(
                  icon: Icons.people_rounded,
                  label: 'Users',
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
