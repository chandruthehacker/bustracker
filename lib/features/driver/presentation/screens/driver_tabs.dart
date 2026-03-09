import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bustracker/core/theme/app_theme.dart';
import 'package:bustracker/core/constants/app_constants.dart';
import 'package:bustracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:bustracker/features/driver/presentation/providers/driver_providers.dart';
import 'package:bustracker/core/errors/app_exception.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// DRIVER ROUTES SCREEN — View and manage saved routes
// ═══════════════════════════════════════════════════════════════════════════════

class DriverRoutesScreen extends ConsumerStatefulWidget {
  const DriverRoutesScreen({super.key});

  @override
  ConsumerState<DriverRoutesScreen> createState() =>
      _DriverRoutesScreenState();
}

class _DriverRoutesScreenState extends ConsumerState<DriverRoutesScreen> {
  int? _expandedIndex;

  @override
  Widget build(BuildContext context) {
    final routesAsync = ref.watch(driverRoutesProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Routes',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Create and manage your bus routes',
                        style: TextStyle(color: Colors.white54, fontSize: 13),
                      ),
                    ],
                  ),
                  // Add route button
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor, AppTheme.accentAmber],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: IconButton(
                      onPressed: () {
                        context.push('/create-route');
                      },
                      icon: const Icon(Icons.add, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Routes list
            Expanded(
              child: routesAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Text(
                    'Error loading routes: $e',
                    style: const TextStyle(color: Colors.white54),
                  ),
                ),
                data: (routes) {
                  if (routes.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.route, size: 64, color: primaryColor.withValues(alpha: 0.5)),
                          const SizedBox(height: 16),
                          const Text(
                            'No routes yet',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tap + to create your first route',
                            style:
                                TextStyle(color: Colors.white54, fontSize: 13),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                    itemCount: routes.length,
                    itemBuilder: (context, index) {
                      final route = routes[index];
                      final isExpanded = _expandedIndex == index;

                      return GestureDetector(
                        onTap: () => setState(() {
                          _expandedIndex = isExpanded ? null : index;
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.darkCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isExpanded
                                  ? primaryColor.withValues(alpha: 0.5)
                                  : primaryColor.withValues(alpha: 0.15),
                              width: isExpanded ? 1.5 : 1,
                            ),
                            boxShadow: isExpanded
                                ? [
                                    BoxShadow(
                                      color: primaryColor.withValues(alpha: 0.15),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Column(
                            children: [
                              // ── Collapsed header row (always visible) ──
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: primaryColor.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(Icons.route, color: primaryColor),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            route.name,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 15,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              if (route.distanceMeters > 0)
                                                _infoChip(
                                                  Icons.straighten,
                                                  '${(route.distanceMeters / 1000).toStringAsFixed(1)} km',
                                                  primaryColor,
                                                ),
                                              if (route.durationSeconds > 0) ...[
                                                const SizedBox(width: 10),
                                                _infoChip(
                                                  Icons.timer_outlined,
                                                  '${(route.durationSeconds / 60).round()} min',
                                                  AppTheme.accentAmber,
                                                ),
                                              ],
                                              const SizedBox(width: 10),
                                              _infoChip(
                                                Icons.pin_drop_outlined,
                                                '${route.stops.length} stop${route.stops.length == 1 ? '' : 's'}',
                                                AppTheme.successGreen,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    AnimatedRotation(
                                      turns: isExpanded ? 0.5 : 0,
                                      duration: const Duration(milliseconds: 200),
                                      child: Icon(
                                        Icons.expand_more,
                                        color: Colors.white54,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // ── Expanded details ──
                              AnimatedCrossFade(
                                firstChild: const SizedBox.shrink(),
                                secondChild: _buildExpandedContent(context, ref, route, primaryColor),
                                crossFadeState: isExpanded
                                    ? CrossFadeState.showSecond
                                    : CrossFadeState.showFirst,
                                duration: const Duration(milliseconds: 250),
                              ),
                            ],
                          ),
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

  Widget _infoChip(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color.withValues(alpha: 0.8), size: 13),
        const SizedBox(width: 3),
        Text(text, style: TextStyle(color: Colors.white54, fontSize: 11)),
      ],
    );
  }

  Widget _buildExpandedContent(
      BuildContext context, WidgetRef ref, dynamic route, Color primaryColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(color: primaryColor.withValues(alpha: 0.15), height: 1),
          const SizedBox(height: 12),

          // ── From / To ──
          _locationRow(Icons.trip_origin, route.startLocation.name, AppTheme.successGreen),
          if (route.stops.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...route.stops.map<Widget>((stop) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _locationRow(Icons.circle, stop.name, AppTheme.accentAmber, iconSize: 10),
                )),
          ],
          const SizedBox(height: 8),
          _locationRow(Icons.location_on, route.endLocation.name, AppTheme.errorRed),

          const SizedBox(height: 16),

          // ── Action Buttons ──
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/create-route', extra: route),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.primaryIndigo,
                    side: BorderSide(color: AppTheme.primaryIndigo.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppTheme.darkCard,
                        title: const Text('Delete Route',
                            style: TextStyle(color: Colors.white)),
                        content: Text(
                          'Are you sure you want to delete "${route.name}"?',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Delete',
                                style: TextStyle(color: Colors.redAccent)),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await ref
                          .read(driverRepositoryProvider)
                          .deleteRoute(route.routeId);
                    }
                  },
                  icon: const Icon(Icons.delete_outline, size: 16),
                  label: const Text('Delete'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.errorRed,
                    side: BorderSide(color: AppTheme.errorRed.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _locationRow(IconData icon, String name, Color color, {double iconSize = 16}) {
    return Row(
      children: [
        Icon(icon, color: color, size: iconSize),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            name,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// DRIVER TRACKING SCREEN — Trip management with list view
// ═══════════════════════════════════════════════════════════════════════════════

class DriverTrackingScreen extends ConsumerStatefulWidget {
  const DriverTrackingScreen({super.key});

  @override
  ConsumerState<DriverTrackingScreen> createState() =>
      _DriverTrackingScreenState();
}

class _DriverTrackingScreenState extends ConsumerState<DriverTrackingScreen> {
  @override
  Widget build(BuildContext context) {
    final tripState = ref.watch(tripControllerProvider);
    final activeTripAsync = ref.watch(activeTripProvider);
    final vehicleAsync = ref.watch(driverVehicleProvider);
    final routesAsync = ref.watch(driverRoutesProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;

    // Show snackbar when an error occurs
    ref.listen<TripControllerState>(tripControllerProvider, (prev, next) {
      if (next.error != null && next.error != prev?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: AppTheme.errorRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      if (next.autoCompleted && !(prev?.autoCompleted ?? false)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Trip auto-completed — you reached the destination!'),
            backgroundColor: AppTheme.successGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Text(
                'Trip Management',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Start, pause, and end your bus trips',
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
              const SizedBox(height: 24),

              // Active trip section
              activeTripAsync.when(
                loading: () => _loadingCard(),
                error: (e, _) => _errorCard(friendlyErrorMessage(e)),
                data: (activeTrip) {
                  if (activeTrip != null) {
                    return _buildActiveTripSection(
                      activeTrip,
                      tripState,
                      vehicleAsync,
                      primaryColor,
                    );
                  }
                  return _buildStartTripSection(
                    routesAsync,
                    vehicleAsync,
                    primaryColor,
                  );
                },
              ),

              // Error display
              if (tripState.error != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.errorRed.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppTheme.errorRed.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppTheme.errorRed, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tripState.error!,
                          style: const TextStyle(
                              color: Colors.white70, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // GPS info
              if (tripState.lastPosition != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.darkCard,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.speed, color: primaryColor, size: 24),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Current Speed',
                              style: TextStyle(
                                  color: Colors.white54, fontSize: 12)),
                          Text(
                            '${(tripState.lastPosition!.speed * 3.6).toStringAsFixed(0)} km/h',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Icon(Icons.gps_fixed,
                          color: tripState.isTracking
                              ? AppTheme.successGreen
                              : Colors.white38),
                      const SizedBox(width: 8),
                      Text(
                        tripState.isTracking ? 'GPS Active' : 'GPS Idle',
                        style: TextStyle(
                          color: tripState.isTracking
                              ? AppTheme.successGreen
                              : Colors.white38,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Trip Tips
              const SizedBox(height: 24),
              const Text(
                'Trip Guidelines',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              _buildTipCard(
                Icons.gps_fixed,
                'GPS sends your location continuously during active trips',
                AppTheme.successGreen,
              ),
              const SizedBox(height: 8),
              _buildTipCard(
                Icons.pause_circle,
                'Pause your trip during extended stops to save battery',
                AppTheme.warningOrange,
              ),
              const SizedBox(height: 8),
              _buildTipCard(
                Icons.stop_circle,
                'End your trip when you reach the final destination',
                AppTheme.errorRed,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActiveTripSection(
    dynamic activeTrip,
    TripControllerState tripState,
    AsyncValue<dynamic> vehicleAsync,
    Color primaryColor,
  ) {
    final isPaused = activeTrip.status == AppConstants.tripPaused;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: (isPaused ? AppTheme.warningOrange : AppTheme.successGreen)
              .withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: isPaused
                      ? AppTheme.warningOrange
                      : AppTheme.successGreen,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: (isPaused
                              ? AppTheme.warningOrange
                              : AppTheme.successGreen)
                          .withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                isPaused ? 'Trip Paused' : 'Trip Active',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Trip ID: ${activeTrip.tripId.substring(0, 8.clamp(0, activeTrip.tripId.length))}...',
            style: const TextStyle(color: Colors.white38, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Text(
            'Started: ${activeTrip.startedAt.toString().split('.').first}',
            style: const TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: tripState.isLoading
                      ? null
                      : () {
                          final vehicle =
                              ref.read(driverVehicleProvider).value;
                          if (vehicle == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Vehicle data not loaded yet. Please wait.'),
                                backgroundColor: AppTheme.warningOrange,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }

                          if (isPaused) {
                            final user = ref.read(currentUserProvider);
                            ref
                                .read(tripControllerProvider.notifier)
                                .resumeTrip(
                                  tripId: activeTrip.tripId,
                                  vehicleId: vehicle.vehicleId,
                                  driverId: user!.uid,
                                );
                          } else {
                            ref
                                .read(tripControllerProvider.notifier)
                                .pauseTrip(
                                  activeTrip.tripId,
                                  vehicle.vehicleId,
                                );
                          }
                        },
                  icon: tripState.isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : Icon(isPaused ? Icons.play_arrow : Icons.pause),
                  label: Text(tripState.isLoading
                      ? 'Loading...'
                      : isPaused
                          ? 'Resume'
                          : 'Pause'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isPaused
                        ? AppTheme.successGreen
                        : AppTheme.warningOrange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: tripState.isLoading
                      ? null
                      : () {
                          final vehicle =
                              ref.read(driverVehicleProvider).value;
                          if (vehicle == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Vehicle data not loaded yet. Please wait.'),
                                backgroundColor: AppTheme.warningOrange,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                            return;
                          }
                          ref
                              .read(tripControllerProvider.notifier)
                              .endTrip(
                                  activeTrip.tripId, vehicle.vehicleId);
                        },
                  icon: const Icon(Icons.stop),
                  label: const Text('End Trip'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.errorRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (tripState.isLoading)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Center(
                child: Text(
                  'Processing...',
                  style: TextStyle(
                    color: primaryColor.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStartTripSection(
    AsyncValue<List<dynamic>> routesAsync,
    AsyncValue<dynamic> vehicleAsync,
    Color primaryColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.play_circle_fill, color: primaryColor, size: 28),
            const SizedBox(width: 12),
            const Text(
              'Start a Trip',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Select a route to start tracking. GPS location will be shared with passengers.',
          style: TextStyle(color: Colors.white54, fontSize: 13),
        ),
        const SizedBox(height: 16),
        routesAsync.when(
          loading: () =>
              const Center(child: CircularProgressIndicator()),
          error: (e, _) =>
              Text(friendlyErrorMessage(e), style: const TextStyle(color: Colors.red)),
          data: (routes) {
            if (routes.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: primaryColor, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Create a route first in the Routes tab.',
                        style:
                            TextStyle(color: Colors.white54, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: routes.map((route) {
                return _RouteCard(
                  route: route,
                  vehicleAsync: vehicleAsync,
                  primaryColor: primaryColor,
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTipCard(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _loadingCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(child: CircularProgressIndicator()),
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

// ═══════════════════════════════════════════════════════════════════════════════
// DRIVER PROFILE SCREEN — with bus management
// ═══════════════════════════════════════════════════════════════════════════════

class DriverProfileScreen extends ConsumerWidget {
  const DriverProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final vehicleAsync = ref.watch(driverVehicleProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
          child: Column(
            children: [
              // Profile header
              CircleAvatar(
                radius: 45,
                backgroundColor: primaryColor.withValues(alpha: 0.2),
                child:
                    const Icon(Icons.person, size: 45, color: Colors.white70),
              ),
              const SizedBox(height: 16),
              Text(
                user?.displayName ?? 'Driver',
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
                  color: _statusColor(user?.approvalStatus ?? 'pending')
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  (user?.approvalStatus ?? 'pending').toUpperCase(),
                  style: TextStyle(
                    color: _statusColor(user?.approvalStatus ?? 'pending'),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Vehicle info card with edit button
              vehicleAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => const SizedBox.shrink(),
                data: (vehicle) {
                  if (vehicle == null) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: AppTheme.warningOrange.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.directions_bus_outlined,
                              color: AppTheme.warningOrange, size: 40),
                          const SizedBox(height: 12),
                          const Text(
                            'No Vehicle Registered',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Please complete your profile to add a vehicle.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white54, fontSize: 13),
                          ),
                        ],
                      ),
                    );
                  }

                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: primaryColor.withValues(alpha: 0.15)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Vehicle Details',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              onPressed: () =>
                                  _showEditVehicleSheet(context, ref, vehicle),
                              icon: Icon(Icons.edit, color: primaryColor, size: 20),
                              tooltip: 'Edit Vehicle',
                              style: IconButton.styleFrom(
                                backgroundColor:
                                    primaryColor.withValues(alpha: 0.1),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _infoRow('Bus Name', vehicle.busName),
                        _infoRow('Bus Number', vehicle.busNumber),
                        _infoRow(
                            'Type',
                            AppConstants.busTypeLabels[vehicle.busType] ??
                                vehicle.busType),
                        _infoRow('Capacity', '${vehicle.seatCapacity} seats'),
                        _infoRow(
                          'Status',
                          vehicle.isActive ? 'Running' : 'Idle',
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // Driver info card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: primaryColor.withValues(alpha: 0.15)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Driver Details',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () =>
                              _showEditDriverSheet(context, ref, user),
                          icon: Icon(Icons.edit,
                              color: primaryColor, size: 20),
                          tooltip: 'Edit Driver Info',
                          style: IconButton.styleFrom(
                            backgroundColor:
                                primaryColor.withValues(alpha: 0.1),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _infoRow('License', user?.licenseNumber ?? 'N/A'),
                    _infoRow('Mobile', user?.mobileNumber ?? 'Not set'),
                    _infoRow('Age', user?.age != null ? '${user!.age}' : 'Not set'),
                    _infoRow('Status', user?.approvalStatus ?? 'pending'),
                    // Profile completeness
                    const SizedBox(height: 8),
                    _buildProfileCompleteness(user),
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
                  icon: const Icon(Icons.logout, color: AppTheme.errorRed),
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

  void _showEditVehicleSheet(
      BuildContext context, WidgetRef ref, dynamic vehicle) {
    final busNameCtrl = TextEditingController(text: vehicle.busName);
    final busNumberCtrl = TextEditingController(text: vehicle.busNumber);
    final capacityCtrl =
        TextEditingController(text: vehicle.seatCapacity.toString());
    String selectedType = vehicle.busType;
    String? selectedState = vehicle.state;
    final districtCtrl =
        TextEditingController(text: vehicle.district ?? '');
    final cityCtrl =
        TextEditingController(text: vehicle.city ?? '');
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                24,
                24,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Edit Vehicle',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _sheetField(busNameCtrl, 'Bus Name', Icons.directions_bus),
                    const SizedBox(height: 12),
                    _sheetField(busNumberCtrl, 'Bus Number', Icons.numbers),
                    const SizedBox(height: 12),
                    _sheetField(capacityCtrl, 'Seat Capacity', Icons.event_seat,
                        keyboardType: TextInputType.number),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedType,
                      dropdownColor: AppTheme.darkCard,
                      decoration: InputDecoration(
                        labelText: 'Bus Type',
                        labelStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: AppTheme.darkCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(Icons.category,
                            color: Colors.white54),
                      ),
                      style: const TextStyle(color: Colors.white),
                      items: AppConstants.busTypes
                          .map((t) => DropdownMenuItem(
                                value: t,
                                child: Text(
                                    AppConstants.busTypeLabels[t] ?? t),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() => selectedType = val);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    // Location fields
                    DropdownButtonFormField<String>(
                      initialValue: selectedState,
                      dropdownColor: AppTheme.darkCard,
                      decoration: InputDecoration(
                        labelText: 'State',
                        labelStyle: const TextStyle(color: Colors.white54),
                        filled: true,
                        fillColor: AppTheme.darkCard,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        prefixIcon: const Icon(Icons.map,
                            color: Colors.white54),
                      ),
                      style: const TextStyle(color: Colors.white),
                      isExpanded: true,
                      items: AppConstants.indianStates
                          .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s, style: const TextStyle(fontSize: 14)),
                              ))
                          .toList(),
                      onChanged: (val) {
                        setSheetState(() => selectedState = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    _sheetField(districtCtrl, 'District', Icons.location_city),
                    const SizedBox(height: 12),
                    _sheetField(cityCtrl, 'City / Town', Icons.place),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isSaving
                            ? null
                            : () async {
                                setSheetState(() => isSaving = true);
                                try {
                                  final repo =
                                      ref.read(driverRepositoryProvider);
                                  await repo.updateVehicle(
                                    vehicle.copyWith(
                                      busName: busNameCtrl.text.trim(),
                                      busNumber: busNumberCtrl.text.trim(),
                                      busType: selectedType,
                                      seatCapacity:
                                          int.tryParse(capacityCtrl.text) ??
                                              vehicle.seatCapacity,
                                      state: selectedState,
                                      district: districtCtrl.text.trim().isNotEmpty
                                          ? districtCtrl.text.trim() : null,
                                      city: cityCtrl.text.trim().isNotEmpty
                                          ? cityCtrl.text.trim() : null,
                                    ),
                                  );
                                  if (ctx.mounted) Navigator.pop(ctx);
                                } catch (e) {
                                  setSheetState(() => isSaving = false);
                                  if (ctx.mounted) {
                                    ScaffoldMessenger.of(ctx).showSnackBar(
                                      SnackBar(
                                          content:
                                              Text(friendlyErrorMessage(e))),
                                    );
                                  }
                                }
                              },
                        child: isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white),
                              )
                            : const Text('Save Changes'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _sheetField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: AppTheme.darkCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        prefixIcon: Icon(icon, color: Colors.white54),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white54, fontSize: 13)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.w500, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildProfileCompleteness(dynamic user) {
    int filled = 0;
    int total = 4;
    if (user?.licenseNumber != null && user!.licenseNumber!.isNotEmpty) filled++;
    if (user?.mobileNumber != null && user!.mobileNumber!.isNotEmpty) filled++;
    if (user?.age != null) filled++;
    if (user?.displayName != null && user!.displayName!.isNotEmpty) filled++;
    final pct = filled / total;
    final color = pct >= 1.0
        ? AppTheme.successGreen
        : pct >= 0.5
            ? AppTheme.warningOrange
            : AppTheme.errorRed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Profile Completeness',
                style: TextStyle(color: Colors.white54, fontSize: 12)),
            Text('$filled/$total',
                style: TextStyle(
                    color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 6,
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  void _showEditDriverSheet(
      BuildContext context, WidgetRef ref, dynamic user) {
    final mobileCtrl =
        TextEditingController(text: user?.mobileNumber ?? '');
    final ageCtrl = TextEditingController(
        text: user?.age != null ? '${user!.age}' : '');
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkSurface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                  24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Edit Driver Info',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _sheetField(mobileCtrl, 'Mobile Number', Icons.phone,
                      keyboardType: TextInputType.phone),
                  const SizedBox(height: 12),
                  _sheetField(ageCtrl, 'Age', Icons.cake,
                      keyboardType: TextInputType.number),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              setSheetState(() => isSaving = true);
                              try {
                                final updates = <String, dynamic>{
                                  'mobileNumber': mobileCtrl.text.trim(),
                                };
                                final parsedAge =
                                    int.tryParse(ageCtrl.text.trim());
                                if (parsedAge != null) {
                                  updates['age'] = parsedAge;
                                }
                                await ref
                                    .read(driverRepositoryProvider)
                                    .updateUserProfile(user!.uid, updates);
                                ref.invalidate(authStateProvider);
                                if (ctx.mounted) Navigator.pop(ctx);
                              } catch (e) {
                                setSheetState(() => isSaving = false);
                                if (ctx.mounted) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(content: Text(friendlyErrorMessage(e))),
                                  );
                                }
                              }
                            },
                      child: isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      'approved' => AppTheme.successGreen,
      'rejected' => AppTheme.errorRed,
      _ => AppTheme.warningOrange,
    };
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// _RouteCard — Expandable route card for trip management
// ═══════════════════════════════════════════════════════════════════════════════

class _RouteCard extends ConsumerStatefulWidget {
  final dynamic route;
  final AsyncValue<dynamic> vehicleAsync;
  final Color primaryColor;

  const _RouteCard({
    required this.route,
    required this.vehicleAsync,
    required this.primaryColor,
  });

  @override
  ConsumerState<_RouteCard> createState() => _RouteCardState();
}

class _RouteCardState extends ConsumerState<_RouteCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    final primaryColor = widget.primaryColor;
    final tripState = ref.watch(tripControllerProvider);
    final isThisRouteLoading =
        tripState.isLoading && tripState.startingRouteId == route.routeId;
    final isAnyLoading = tripState.isLoading;

    final fromName = route.startLocation.name ?? 'Start';
    final toName = route.endLocation.name ?? 'End';
    final distKm = (route.distanceMeters / 1000).toStringAsFixed(1);
    final durMin = (route.durationSeconds / 60).round();
    final stopsCount = route.stops.length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () => setState(() => _expanded = !_expanded),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppTheme.darkCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: primaryColor.withValues(alpha: 0.2),
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Row 1: Route icon + name + expand arrow
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.route, color: primaryColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      route.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.white38,
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Row 2: From → To
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppTheme.successGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      fromName,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(Icons.arrow_forward,
                        color: Colors.white38, size: 14),
                  ),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppTheme.errorRed,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      toName,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              // Expanded section — details + actions
              if (_expanded) ...[
                const SizedBox(height: 12),
                const Divider(color: Colors.white12, height: 1),
                const SizedBox(height: 12),

                // Stats row
                if (route.distanceMeters > 0 || route.durationSeconds > 0)
                  Row(
                    children: [
                      _statChip(Icons.straighten, '$distKm km', primaryColor),
                      const SizedBox(width: 10),
                      _statChip(
                          Icons.access_time, '$durMin min', AppTheme.accentAmber),
                      const SizedBox(width: 10),
                      _statChip(Icons.pin_drop,
                          '$stopsCount stop${stopsCount == 1 ? '' : 's'}',
                          AppTheme.warningOrange),
                    ],
                  ),

                // Stops list
                if (stopsCount > 0) ...[
                  const SizedBox(height: 12),
                  const Text('Stops',
                      style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  ...route.stops.map<Widget>((stop) {
                    final name = stop.name ?? 'Stop';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: AppTheme.accentAmber,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              name,
                              style: const TextStyle(
                                  color: Colors.white60, fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],

                const SizedBox(height: 14),

                // Action buttons: Start Trip + Edit Route
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: isAnyLoading
                            ? null
                            : () {
                                final vehicle = widget.vehicleAsync.value;
                                if (vehicle == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'No vehicle found. Update your profile.')),
                                  );
                                  return;
                                }
                                ref
                                    .read(tripControllerProvider.notifier)
                                    .startTrip(
                                      routeId: route.routeId,
                                      vehicleId: vehicle.vehicleId,
                                    );
                              },
                        icon: isThisRouteLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.play_arrow, size: 18),
                        label: Text(
                            isThisRouteLoading ? 'Starting...' : 'Start Trip'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              AppTheme.successGreen.withValues(alpha: 0.9),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          context.push('/create-route', extra: route);
                        },
                        icon: Icon(Icons.edit, color: primaryColor, size: 18),
                        label: Text('Edit Route',
                            style: TextStyle(color: primaryColor)),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                              color: primaryColor.withValues(alpha: 0.5)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ] else ...[
                // Collapsed: show Start Trip button inline
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: isAnyLoading
                            ? null
                            : () {
                                final vehicle = widget.vehicleAsync.value;
                                if (vehicle == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'No vehicle found. Update your profile.')),
                                  );
                                  return;
                                }
                                ref
                                    .read(tripControllerProvider.notifier)
                                    .startTrip(
                                      routeId: route.routeId,
                                      vehicleId: vehicle.vehicleId,
                                    );
                              },
                        icon: isThisRouteLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.play_arrow, size: 18),
                        label: Text(
                            isThisRouteLoading ? 'Starting...' : 'Start Trip'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              AppTheme.successGreen.withValues(alpha: 0.9),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        context.push('/create-route', extra: route);
                      },
                      icon: Icon(Icons.edit, color: primaryColor, size: 16),
                      label: Text('Edit',
                          style: TextStyle(color: primaryColor, fontSize: 13)),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                            color: primaryColor.withValues(alpha: 0.5)),
                        padding: const EdgeInsets.symmetric(
                            vertical: 10, horizontal: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _statChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          const SizedBox(width: 4),
          Text(text,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
