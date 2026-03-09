import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:bustracker/core/theme/app_theme.dart';
import 'package:bustracker/core/constants/app_constants.dart';
import 'package:bustracker/core/utils/geo_utils.dart';
import 'package:bustracker/core/utils/location_permission_helper.dart';
import 'package:bustracker/features/passenger/presentation/providers/passenger_providers.dart';

/// Full-page view of all nearby buses with adjustable radius.
class ViewAllBusesScreen extends ConsumerStatefulWidget {
  const ViewAllBusesScreen({super.key});

  @override
  ConsumerState<ViewAllBusesScreen> createState() =>
      _ViewAllBusesScreenState();
}

class _ViewAllBusesScreenState extends ConsumerState<ViewAllBusesScreen> {
  double _radius = AppConstants.defaultSearchRadiusKm;
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    final granted =
        await LocationPermissionHelper.checkAndRequestLocationPermission(
            context);
    if (!granted || !mounted) return;
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      setState(() => _currentPosition = pos);
      ref.read(userPositionProvider.notifier).set(NearbyVehiclesParams(
        latitude: pos.latitude,
        longitude: pos.longitude,
        radiusKm: _radius,
      ));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to get your location. Please check location permissions.')),
        );
      }
    }
  }

  void _updateRadius(double radius) {
    setState(() => _radius = radius);
    if (_currentPosition != null) {
      ref.read(userPositionProvider.notifier).set(NearbyVehiclesParams(
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        radiusKm: radius,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final nearbyBuses = ref.watch(nearbyVehiclesProvider);

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.darkSurface,
        title: const Text('Nearby Buses',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            onPressed: _loadLocation,
            icon: Icon(Icons.refresh, color: primaryColor),
          ),
        ],
      ),
      body: Column(
        children: [
          // Radius selector
          Container(
            color: AppTheme.darkSurface,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Search Radius',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_radius.toInt()} km',
                        style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _radius,
                  min: 1,
                  max: 50,
                  divisions: 49,
                  onChanged: _updateRadius,
                ),
              ],
            ),
          ),

          // Bus count header
          nearbyBuses.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (vehicles) => Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Text(
                '${vehicles.length} bus${vehicles.length == 1 ? '' : 'es'} found within ${_radius.toInt()} km',
                style: const TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ),
          ),

          // Bus list
          Expanded(
            child: nearbyBuses.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline,
                        size: 48, color: AppTheme.errorRed),
                    const SizedBox(height: 12),
                    const Text('Failed to load nearby buses.\nPlease check your connection.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white54)),
                  ],
                ),
              ),
              data: (vehicles) {
                if (vehicles.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.directions_bus,
                            size: 64,
                            color: primaryColor.withValues(alpha: 0.3)),
                        const SizedBox(height: 16),
                        const Text(
                          'No buses found nearby',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Try increasing the search radius',
                          style: TextStyle(
                              color: Colors.white54, fontSize: 13),
                        ),
                      ],
                    ),
                  );
                }

                // Sort by distance
                final sorted = [...vehicles];
                if (_currentPosition != null) {
                  sorted.sort((a, b) {
                    final dA = a.location != null
                        ? GeoUtils.haversineDistanceKm(
                            _currentPosition!.latitude,
                            _currentPosition!.longitude,
                            a.location!.latitude,
                            a.location!.longitude)
                        : double.infinity;
                    final dB = b.location != null
                        ? GeoUtils.haversineDistanceKm(
                            _currentPosition!.latitude,
                            _currentPosition!.longitude,
                            b.location!.latitude,
                            b.location!.longitude)
                        : double.infinity;
                    return dA.compareTo(dB);
                  });
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: sorted.length,
                  itemBuilder: (context, index) {
                    final v = sorted[index];
                    final distance = _currentPosition != null &&
                            v.location != null
                        ? GeoUtils.haversineDistanceKm(
                            _currentPosition!.latitude,
                            _currentPosition!.longitude,
                            v.location!.latitude,
                            v.location!.longitude)
                        : 0.0;
                    final eta = GeoUtils.estimateEta(distance);
                    final statusColor = distance < 2
                        ? AppTheme.successGreen
                        : distance < 5
                            ? AppTheme.warningOrange
                            : Colors.blueAccent;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: statusColor.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(Icons.directions_bus,
                                color: statusColor, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  v.busName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${v.busNumber} · ${AppConstants.busTypeLabels[v.busType] ?? v.busType}',
                                  style: const TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: statusColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '$eta · ${GeoUtils.formatDistance(distance)} · ${v.seatCapacity} seats',
                                      style: const TextStyle(
                                        color: Colors.white54,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded,
                              color: Colors.white30, size: 22),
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
    );
  }
}
