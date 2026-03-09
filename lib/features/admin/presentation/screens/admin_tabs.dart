import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:bustracker/core/theme/app_theme.dart';
import 'package:bustracker/features/admin/presentation/providers/admin_providers.dart';
import 'package:bustracker/features/auth/domain/entities/user.dart';
import 'package:bustracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:bustracker/core/errors/app_exception.dart';

// ═════════════════════════════════════════════════════════════════════════════
// ADMIN DASHBOARD SCREEN
// ═════════════════════════════════════════════════════════════════════════════

class AdminDashboardScreen extends ConsumerWidget {
  final void Function(int tabIndex)? onNavigateTab;

  const AdminDashboardScreen({super.key, this.onNavigateTab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardStatsProvider);
    final pendingAsync = ref.watch(pendingRequestsProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(dashboardStatsProvider);
            ref.invalidate(pendingRequestsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor, AppTheme.accentAmber],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.admin_panel_settings,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Admin Dashboard',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'System overview & management',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Stats grid
              statsAsync.when(
                loading: () => const SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => _errorCard('Failed to load stats: $e'),
                data: (stats) => Column(
                  children: [
                    Row(
                      children: [
                        _statCard('Total Users', stats['totalUsers'] ?? 0,
                            Icons.group, primaryColor, onTap: () => onNavigateTab?.call(2)),
                        const SizedBox(width: 12),
                        _statCard('Drivers', stats['drivers'] ?? 0,
                            Icons.drive_eta, AppTheme.accentAmber, onTap: () => onNavigateTab?.call(2)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _statCard('Passengers', stats['passengers'] ?? 0,
                            Icons.person, AppTheme.successGreen, onTap: () => onNavigateTab?.call(2)),
                        const SizedBox(width: 12),
                        _statCard('Vehicles', stats['totalVehicles'] ?? 0,
                            Icons.directions_bus, Colors.cyanAccent),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _statCard(
                            'Pending',
                            stats['pendingApprovals'] ?? 0,
                            Icons.hourglass_empty,
                            Colors.orange,
                            onTap: () => onNavigateTab?.call(1)),
                        const SizedBox(width: 12),
                        _statCard('Active Trips', stats['activeTrips'] ?? 0,
                            Icons.route, Colors.lightBlueAccent),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _statCard('Banned', stats['bannedUsers'] ?? 0,
                            Icons.block, AppTheme.errorRed, onTap: () => onNavigateTab?.call(2)),
                        const SizedBox(width: 12),
                        const Expanded(child: SizedBox.shrink()),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // System Health
              const Text(
                'System Health',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.successGreen.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    _healthRow('Firebase Auth', true),
                    const SizedBox(height: 10),
                    _healthRow('Firestore DB', true),
                    const SizedBox(height: 10),
                    _healthRow('Realtime DB', true),
                    const SizedBox(height: 10),
                    statsAsync.when(
                      data: (s) => _healthRow(
                        'Active Trips',
                        true,
                        subtitle: '${s['activeTrips'] ?? 0} running now',
                      ),
                      loading: () => _healthRow('Active Trips', true, subtitle: 'Loading...'),
                      error: (_, __) => _healthRow('Active Trips', false, subtitle: 'Error'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Pending approvals preview
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pending Approvals',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => onNavigateTab?.call(1),
                    child: Text(
                      'View All',
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              pendingAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => _errorCard('Failed to load: $e'),
                data: (requests) {
                  if (requests.isEmpty) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCard,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Center(
                        child: Text(
                          'No pending approvals',
                          style: TextStyle(color: Colors.white38, fontSize: 13),
                        ),
                      ),
                    );
                  }
                  // Show up to 3 recent pending approvals
                  final preview = requests.take(3).toList();
                  return Column(
                    children: preview.map((req) => Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.orange.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.person_add, color: Colors.orange, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  req.driverName ?? req.driverEmail,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Wants to register as driver',
                                  style: const TextStyle(color: Colors.white38, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: Colors.white24, size: 20),
                        ],
                      ),
                    )).toList(),
                  );
                },
              ),

              const SizedBox(height: 28),

              // Quick actions
              const Text(
                'Quick Actions',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _quickActionTile(
                'Review Pending Approvals',
                'Approve or reject driver registrations',
                Icons.how_to_reg,
                Colors.orange,
                onTap: () => onNavigateTab?.call(1),
              ),
              const SizedBox(height: 8),
              _quickActionTile(
                'Manage Users',
                'Suspend or ban problematic accounts',
                Icons.manage_accounts,
                primaryColor,
                onTap: () => onNavigateTab?.call(2),
              ),
              const SizedBox(height: 8),
              _quickActionTile(
                'Monitor Vehicles',
                'View all registered vehicles and their status',
                Icons.directions_bus,
                Colors.cyanAccent,
                onTap: () => onNavigateTab?.call(2),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(String label, int value, IconData icon, Color color,
      {VoidCallback? onTap}) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.darkCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: color, size: 24),
                  if (onTap != null)
                    Icon(Icons.open_in_new, color: color.withValues(alpha: 0.4), size: 14),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                value.toString(),
                style: TextStyle(
                  color: color,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(color: Colors.white54, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _healthRow(String label, bool healthy, {String? subtitle}) {
    return Row(
      children: [
        Icon(
          healthy ? Icons.check_circle : Icons.error,
          color: healthy ? AppTheme.successGreen : AppTheme.errorRed,
          size: 18,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 13)),
        ),
        if (subtitle != null)
          Text(subtitle,
              style: TextStyle(
                color: healthy ? Colors.white38 : AppTheme.errorRed,
                fontSize: 12,
              ))
        else
          Text(
            healthy ? 'Online' : 'Error',
            style: TextStyle(
              color: healthy ? AppTheme.successGreen : AppTheme.errorRed,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }

  Widget _quickActionTile(
      String title, String subtitle, IconData icon, Color color,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.darkCard,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle,
                      style:
                          const TextStyle(color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.white24),
          ],
        ),
      ),
    );
  }

  Widget _errorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.errorRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(message,
          style: const TextStyle(color: AppTheme.errorRed, fontSize: 13)),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// ADMIN APPROVALS SCREEN
// ═════════════════════════════════════════════════════════════════════════════

class AdminApprovalsScreen extends ConsumerWidget {
  const AdminApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestsAsync = ref.watch(pendingRequestsProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Pending Approvals',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Review and approve driver registrations',
                    style: TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: requestsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Text(friendlyErrorMessage(e),
                      style: const TextStyle(color: Colors.white54)),
                ),
                data: (requests) {
                  if (requests.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle,
                              size: 64,
                              color: AppTheme.successGreen.withValues(alpha: 0.5)),
                          const SizedBox(height: 16),
                          const Text(
                            'All caught up!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'No pending approval requests',
                            style:
                                TextStyle(color: Colors.white54, fontSize: 13),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                    itemCount: requests.length,
                    itemBuilder: (context, index) {
                      final req = requests[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.darkCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.orange.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor:
                                      primaryColor.withValues(alpha: 0.2),
                                  child: const Icon(Icons.person,
                                      color: Colors.white70, size: 20),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        req.driverName ??
                                            req.driverEmail,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                                      Text(
                                        req.driverEmail,
                                        style: const TextStyle(
                                            color: Colors.white38,
                                            fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Text(
                                    'PENDING',
                                    style: TextStyle(
                                      color: Colors.orange,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _infoRow('License', req.licenseNumber ?? 'N/A'),
                            _infoRow('Bus', '${req.busName ?? 'N/A'} (${req.busNumber ?? 'N/A'})'),
                            _infoRow('Type', req.busType ?? 'N/A'),
                            _infoRow('Seats', '${req.seatCapacity ?? 'N/A'}'),
                            _infoRow(
                              'Requested',
                              req.requestedAt
                                  .toString()
                                  .split('.')
                                  .first,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _showRejectDialog(
                                        context, ref, req.requestId, req.driverUid),
                                    icon: const Icon(Icons.close,
                                        color: AppTheme.errorRed, size: 18),
                                    label: const Text('Reject',
                                        style: TextStyle(
                                            color: AppTheme.errorRed)),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                          color: AppTheme.errorRed),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      final user =
                                          ref.read(currentUserProvider);
                                      if (user == null) return;
                                      ref
                                          .read(adminRepositoryProvider)
                                          .approveDriver(
                                            req.requestId,
                                            req.driverUid,
                                            user.uid,
                                          );
                                    },
                                    icon: const Icon(Icons.check,
                                        size: 18),
                                    label: const Text('Approve'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          AppTheme.successGreen,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(label,
                style:
                    const TextStyle(color: Colors.white38, fontSize: 12)),
          ),
          Expanded(
            child: Text(value,
                style:
                    const TextStyle(color: Colors.white70, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(
      BuildContext context, WidgetRef ref, String requestId, String driverUid) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.darkSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Reject Request',
            style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: reasonController,
          style: const TextStyle(color: Colors.white),
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Reason for rejection...',
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: AppTheme.darkCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final user = ref.read(currentUserProvider);
              if (user == null) return;
              ref.read(adminRepositoryProvider).rejectDriver(
                    requestId,
                    driverUid,
                    user.uid,
                    reasonController.text.trim(),
                  );
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorRed,
            ),
            child: const Text('Reject',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// ADMIN USERS SCREEN
// ═════════════════════════════════════════════════════════════════════════════

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'User Management',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            TabBar(
              controller: _tabController,
              indicatorColor: primaryColor,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white38,
              tabs: const [
                Tab(text: 'Drivers'),
                Tab(text: 'Passengers'),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _UserListView(
                    provider: allDriversProvider,
                    emptyIcon: Icons.drive_eta,
                    emptyLabel: 'No drivers registered',
                  ),
                  _UserListView(
                    provider: allPassengersProvider,
                    emptyIcon: Icons.person,
                    emptyLabel: 'No passengers registered',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserListView extends ConsumerWidget {
  final StreamProvider provider;
  final IconData emptyIcon;
  final String emptyLabel;

  const _UserListView({
    required this.provider,
    required this.emptyIcon,
    required this.emptyLabel,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(provider);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return usersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child:
            Text(friendlyErrorMessage(e), style: const TextStyle(color: Colors.white54)),
      ),
      data: (users) {
        final userList = users as List;
        if (userList.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(emptyIcon, size: 64, color: Colors.white24),
                const SizedBox(height: 16),
                Text(emptyLabel,
                    style: const TextStyle(color: Colors.white54)),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
          itemCount: userList.length,
          itemBuilder: (context, index) {
            final user = userList[index];
            final isBanned = user.isBanned;
            final isActive = user.isActive;

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(14),
                border: isBanned
                    ? Border.all(
                        color: AppTheme.errorRed.withValues(alpha: 0.3))
                    : null,
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                leading: CircleAvatar(
                  backgroundColor: isBanned
                      ? AppTheme.errorRed.withValues(alpha: 0.2)
                      : primaryColor.withValues(alpha: 0.2),
                  child: Icon(
                    isBanned ? Icons.block : Icons.person,
                    color: isBanned ? AppTheme.errorRed : Colors.white70,
                  ),
                ),
                title: Text(
                  user.displayName ?? user.email,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.email,
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _statusBadge(
                          isBanned
                              ? 'BANNED'
                              : isActive
                                  ? 'ACTIVE'
                                  : (user.role == UserRole.driver && user.approvalStatus == 'pending')
                                      ? 'PENDING APPROVAL'
                                      : 'SUSPENDED',
                          isBanned
                              ? AppTheme.errorRed
                              : isActive
                                  ? AppTheme.successGreen
                                  : (user.role == UserRole.driver && user.approvalStatus == 'pending')
                                      ? Colors.blue
                                      : Colors.orange,
                        ),
                        if (user.role == UserRole.driver) ...[
                          const SizedBox(width: 6),
                          _statusBadge(
                            user.approvalStatus.toUpperCase(),
                            user.approvalStatus == 'approved'
                                ? AppTheme.successGreen
                                : user.approvalStatus == 'rejected'
                                    ? AppTheme.errorRed
                                    : Colors.orange,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                trailing: PopupMenuButton<String>(
                  icon:
                      const Icon(Icons.more_vert, color: Colors.white38),
                  color: AppTheme.darkSurface,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  onSelected: (action) =>
                      _handleAction(context, ref, action, user),
                  itemBuilder: (ctx) {
                    final isPendingDriver = user.role == UserRole.driver &&
                        user.approvalStatus == 'pending';

                    return [
                      // Pending-approval drivers get Approve / Reject
                      if (isPendingDriver) ...[
                        const PopupMenuItem(
                          value: 'approve_pending',
                          child: Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: AppTheme.successGreen, size: 18),
                              SizedBox(width: 8),
                              Text('Approve Driver',
                                  style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'reject_pending',
                          child: Row(
                            children: [
                              Icon(Icons.cancel,
                                  color: AppTheme.errorRed, size: 18),
                              SizedBox(width: 8),
                              Text('Reject Driver',
                                  style: TextStyle(color: AppTheme.errorRed)),
                            ],
                          ),
                        ),
                      ],
                      // Regular suspend / unsuspend / ban for non-pending users
                      if (!isPendingDriver && !isBanned && isActive)
                        const PopupMenuItem(
                          value: 'suspend',
                          child: Row(
                            children: [
                              Icon(Icons.pause_circle,
                                  color: Colors.orange, size: 18),
                              SizedBox(width: 8),
                              Text('Suspend',
                                  style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        ),
                      if (!isPendingDriver && !isBanned && !isActive)
                        const PopupMenuItem(
                          value: 'unsuspend',
                          child: Row(
                            children: [
                              Icon(Icons.play_circle,
                                  color: AppTheme.successGreen, size: 18),
                              SizedBox(width: 8),
                              Text('Unsuspend',
                                  style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        ),
                      if (!isBanned)
                        const PopupMenuItem(
                          value: 'ban',
                          child: Row(
                            children: [
                              Icon(Icons.block,
                                  color: AppTheme.errorRed, size: 18),
                              SizedBox(width: 8),
                              Text('Ban',
                                  style: TextStyle(color: AppTheme.errorRed)),
                            ],
                          ),
                        ),
                      if (isBanned)
                        const PopupMenuItem(
                          value: 'unban',
                          child: Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: AppTheme.successGreen, size: 18),
                              SizedBox(width: 8),
                              Text('Unban',
                                  style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        ),
                    ];
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _handleAction(BuildContext context, WidgetRef ref, String action, UserEntity user) {
    final repo = ref.read(adminRepositoryProvider);
    switch (action) {
      case 'suspend':
        repo.suspendUser(user.uid);
        break;
      case 'unsuspend':
        repo.unsuspendUser(user.uid);
        break;
      case 'ban':
        repo.banUser(user.uid);
        break;
      case 'unban':
        repo.unbanUser(user.uid);
        break;
      case 'approve_pending':
        _approvePendingDriver(context, ref, user);
        break;
      case 'reject_pending':
        _rejectPendingDriver(context, ref, user);
        break;
    }
  }

  Future<void> _approvePendingDriver(
      BuildContext context, WidgetRef ref, UserEntity user) async {
    try {
      final repo = ref.read(adminRepositoryProvider);
      final currentUser = ref.read(currentUserProvider);
      // Find the matching adminQueue entry for this driver
      final queueSnap = await FirebaseFirestore.instance
          .collection('adminQueue')
          .where('driverId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'pending')
          .limit(1)
          .get();

      if (queueSnap.docs.isNotEmpty) {
        await repo.approveDriver(
          queueSnap.docs.first.id,
          user.uid,
          currentUser?.uid ?? 'admin',
        );
      } else {
        // No queue entry exists — directly approve the user doc
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
          'approvalStatus': 'approved',
          'isActive': true,
        });
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Driver approved successfully')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${friendlyErrorMessage(e)}')),
        );
      }
    }
  }

  Future<void> _rejectPendingDriver(
      BuildContext context, WidgetRef ref, UserEntity user) async {
    try {
      final repo = ref.read(adminRepositoryProvider);
      final currentUser = ref.read(currentUserProvider);
      final queueSnap = await FirebaseFirestore.instance
          .collection('adminQueue')
          .where('driverId', isEqualTo: user.uid)
          .where('status', isEqualTo: 'pending')
          .limit(1)
          .get();

      if (queueSnap.docs.isNotEmpty) {
        await repo.rejectDriver(
          queueSnap.docs.first.id,
          user.uid,
          currentUser?.uid ?? 'admin',
          'Rejected from users list',
        );
      } else {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({'approvalStatus': 'rejected'});
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Driver rejected')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${friendlyErrorMessage(e)}')),
        );
      }
    }
  }

  Widget _statusBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// ═════════════════════════════════════════════════════════════════════════════
// ADMIN PROFILE SCREEN
// ═════════════════════════════════════════════════════════════════════════════

class AdminProfileScreen extends ConsumerWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [primaryColor, AppTheme.accentAmber],
                  ),
                ),
                child: CircleAvatar(
                  radius: 43,
                  backgroundColor: AppTheme.darkCard,
                  child: const Icon(Icons.admin_panel_settings,
                      size: 40, color: Colors.white70),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                user?.displayName ?? 'Administrator',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                user?.email ?? '',
                style: const TextStyle(color: Colors.white54, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      primaryColor.withValues(alpha: 0.3),
                      AppTheme.accentAmber.withValues(alpha: 0.3),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'ADMIN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Account details
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: primaryColor.withValues(alpha: 0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Account Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _infoRow('Email', user?.email ?? 'N/A'),
                    _infoRow('Role', 'Administrator'),
                    _infoRow(
                      'Status',
                      (user?.isActive ?? true) ? 'Active' : 'Inactive',
                    ),
                    _infoRow(
                      'Joined',
                      user?.createdAt.toString().split(' ').first ?? 'N/A',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Sign out
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    await ref.read(authRepositoryProvider).signOut();
                    if (context.mounted) context.go('/login');
                  },
                  icon:
                      const Icon(Icons.logout, color: AppTheme.errorRed),
                  label: const Text('Sign Out',
                      style: TextStyle(color: AppTheme.errorRed)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppTheme.errorRed),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white54, fontSize: 13)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 13)),
        ],
      ),
    );
  }
}
