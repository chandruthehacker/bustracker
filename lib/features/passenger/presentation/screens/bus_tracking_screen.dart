import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:bustracker/core/theme/app_theme.dart';
import 'package:bustracker/core/utils/geo_utils.dart';
import 'package:bustracker/core/utils/location_permission_helper.dart';
import 'package:bustracker/core/utils/polyline_utils.dart';
import 'package:bustracker/features/passenger/presentation/providers/passenger_providers.dart';

/// Full-screen bus tracking page with live location, route polyline,
/// distance / ETA, heading status, and a collapsible details panel.
class BusTrackingScreen extends ConsumerStatefulWidget {
  final String vehicleId;
  const BusTrackingScreen({super.key, required this.vehicleId});

  @override
  ConsumerState<BusTrackingScreen> createState() => _BusTrackingScreenState();
}

class _BusTrackingScreenState extends ConsumerState<BusTrackingScreen> {
  final Completer<GoogleMapController> _mapController = Completer();
  Position? _myPosition;
  bool _followBus = true;
  MapType _mapType = MapType.normal;

  // Track previous distance to determine approach/retreat
  double? _prevDistKm;
  bool? _isApproaching; // null = unknown, true = coming closer, false = moving away

  static const CameraPosition _fallback = CameraPosition(
    target: LatLng(12.9716, 77.5946),
    zoom: 14,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(selectedVehicleIdProvider.notifier).set(widget.vehicleId);
      _checkLocationAndStart();
    });
  }

  Future<void> _checkLocationAndStart() async {
    final granted =
        await LocationPermissionHelper.checkAndRequestLocationPermission(
            context);
    if (granted) {
      _acquirePosition();
      _startPositionUpdates();
    }
  }

  StreamSubscription<Position>? _positionSub;

  void _startPositionUpdates() {
    _positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen(
      (pos) {
        if (mounted) setState(() => _myPosition = pos);
      },
      onError: (error) {
        debugPrint('Passenger position stream error: $error');
        // Silently degrade — map still works, just no blue dot updates
      },
    );
  }

  @override
  void dispose() {
    _positionSub?.cancel();
    if (_mapController.isCompleted) {
      _mapController.future.then((c) => c.dispose());
    }
    super.dispose();
  }

  Future<void> _acquirePosition() async {
    try {
      // 1. Try last-known position for instant display
      final lastPos = await Geolocator.getLastKnownPosition();
      if (lastPos != null && mounted) {
        setState(() => _myPosition = lastPos);
      }

      // 2. Then get high-accuracy position (with timeout)
      final pos = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      ).timeout(const Duration(seconds: 10));
      if (mounted) setState(() => _myPosition = pos);
    } catch (e) {
      debugPrint('Failed to acquire position: $e');
    }
  }

  /// Check if a position is within [thresholdMeters] of any segment on the polyline.
  bool _isPositionNearPolyline(
    LatLng position,
    List<LatLng> polyline, {
    double thresholdMeters = 500,
  }) {
    final thresholdKm = thresholdMeters / 1000;
    for (int i = 0; i < polyline.length - 1; i++) {
      final dist = _distanceToSegmentKm(
        position, polyline[i], polyline[i + 1],
      );
      if (dist <= thresholdKm) return true;
    }
    // Also check distance to each vertex (handles single-point edge cases)
    for (final pt in polyline) {
      final d = GeoUtils.haversineDistanceKm(
        position.latitude, position.longitude, pt.latitude, pt.longitude,
      );
      if (d <= thresholdKm) return true;
    }
    return false;
  }

  /// Approximate perpendicular distance from [point] to the segment [a]-[b] in km.
  double _distanceToSegmentKm(LatLng point, LatLng a, LatLng b) {
    final dAB = GeoUtils.haversineDistanceKm(
        a.latitude, a.longitude, b.latitude, b.longitude);
    if (dAB < 0.001) {
      // Segment is essentially a point
      return GeoUtils.haversineDistanceKm(
          point.latitude, point.longitude, a.latitude, a.longitude);
    }
    // Project point onto line segment using dot-product approximation
    final dxAB = b.longitude - a.longitude;
    final dyAB = b.latitude - a.latitude;
    final dxAP = point.longitude - a.longitude;
    final dyAP = point.latitude - a.latitude;
    var t = (dxAP * dxAB + dyAP * dyAB) / (dxAB * dxAB + dyAB * dyAB);
    t = t.clamp(0.0, 1.0);
    final projLat = a.latitude + t * dyAB;
    final projLng = a.longitude + t * dxAB;
    return GeoUtils.haversineDistanceKm(
        point.latitude, point.longitude, projLat, projLng);
  }

  double _bearingBetween(double lat1, double lon1, double lat2, double lon2) {
    final dLon = _toRad(lon2 - lon1);
    final y = math.sin(dLon) * math.cos(_toRad(lat2));
    final x = math.cos(_toRad(lat1)) * math.sin(_toRad(lat2)) -
        math.sin(_toRad(lat1)) * math.cos(_toRad(lat2)) * math.cos(dLon);
    return (_toDeg(math.atan2(y, x)) + 360) % 360;
  }

  double _toRad(double deg) => deg * math.pi / 180;
  double _toDeg(double rad) => rad * 180 / math.pi;

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final liveLocation = ref.watch(liveVehicleLocationProvider);
    final vehicleAsync = ref.watch(vehicleDetailsProvider(widget.vehicleId));

    final markers = <Marker>{};
    final polylines = <Polyline>{};
    LatLng? busLatLng;
    double? busHeading;
    double? busSpeed;

    liveLocation.whenData((data) {
      if (data != null) {
        final lat = (data['latitude'] as num?)?.toDouble();
        final lng = (data['longitude'] as num?)?.toDouble();
        busHeading = (data['heading'] as num?)?.toDouble();
        busSpeed = (data['speed'] as num?)?.toDouble();
        if (lat != null && lng != null) {
          busLatLng = LatLng(lat, lng);
          markers.add(Marker(
            markerId: const MarkerId('bus'),
            position: busLatLng!,
            rotation: busHeading ?? 0,
            anchor: const Offset(0.5, 0.5),
            icon: BitmapDescriptor.defaultMarkerWithHue(
                BitmapDescriptor.hueAzure),
            infoWindow: const InfoWindow(title: 'Bus Location'),
          ));
        }
      }
    });

    if (_myPosition != null) {
      markers.add(Marker(
        markerId: const MarkerId('me'),
        position: LatLng(_myPosition!.latitude, _myPosition!.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: const InfoWindow(title: 'My Location'),
      ));
    }

    String? currentRouteId;
    Map<String, dynamic>? routeData;
    List<LatLng> routePoints = [];
    vehicleAsync.whenData((vehicle) {
      if (vehicle != null && vehicle.currentRouteId != null) {
        currentRouteId = vehicle.currentRouteId;
      }
    });
    if (currentRouteId != null) {
      final routeAsync = ref.watch(routeDetailsProvider(currentRouteId!));
      routeAsync.whenData((data) {
        if (data == null) return;
        routeData = data;
        final encoded = data['encodedPolyline'] as String?;
        if (encoded != null && encoded.isNotEmpty) {
          final points = decodePolyline(encoded);
          routePoints = points;
          if (points.isNotEmpty) {
            polylines.add(Polyline(
              polylineId: const PolylineId('route'),
              points: points,
              color: primaryColor.withValues(alpha: 0.7),
              width: 5,
              patterns: [PatternItem.dash(20), PatternItem.gap(10)],
            ));
          }
        }
        final startLoc = data['startLocation'] as Map<String, dynamic>?;
        if (startLoc != null) {
          final lat = (startLoc['latitude'] as num?)?.toDouble();
          final lng = (startLoc['longitude'] as num?)?.toDouble();
          if (lat != null && lng != null) {
            markers.add(Marker(
              markerId: const MarkerId('routeStart'),
              position: LatLng(lat, lng),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueGreen),
              infoWindow: InfoWindow(
                  title: 'Start',
                  snippet: startLoc['name'] as String? ?? ''),
            ));
          }
        }
        final endLoc = data['endLocation'] as Map<String, dynamic>?;
        if (endLoc != null) {
          final lat = (endLoc['latitude'] as num?)?.toDouble();
          final lng = (endLoc['longitude'] as num?)?.toDouble();
          if (lat != null && lng != null) {
            markers.add(Marker(
              markerId: const MarkerId('routeEnd'),
              position: LatLng(lat, lng),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueRed),
              infoWindow: InfoWindow(
                  title: 'End', snippet: endLoc['name'] as String? ?? ''),
            ));
          }
        }
      });
    }

    // Distance, ETA & heading
    double? distKm;
    String eta = '--';
    if (busLatLng != null && _myPosition != null) {
      distKm = GeoUtils.haversineDistanceKm(
        _myPosition!.latitude,
        _myPosition!.longitude,
        busLatLng!.latitude,
        busLatLng!.longitude,
      );
      eta = GeoUtils.estimateEta(distKm);

      if (_prevDistKm != null) {
        final diff = _prevDistKm! - distKm;
        if (diff.abs() > 0.01) {
          _isApproaching = diff > 0;
        }
      }
      _prevDistKm = distKm;
    }

    String headingStatus = 'Unknown';
    IconData headingIcon = Icons.help_outline;
    Color headingColor = Colors.white54;

    if (busLatLng != null && _myPosition != null && busHeading != null) {
      final bearingToPassenger = _bearingBetween(
        busLatLng!.latitude,
        busLatLng!.longitude,
        _myPosition!.latitude,
        _myPosition!.longitude,
      );
      final angleDiff =
          ((busHeading! - bearingToPassenger + 360) % 360).abs();
      final isHeadingToward = angleDiff < 60 || angleDiff > 300;

      if (_isApproaching == true || isHeadingToward) {
        headingStatus = 'Heading toward you';
        headingIcon = Icons.trending_down;
        headingColor = AppTheme.successGreen;
      } else if (_isApproaching == false) {
        headingStatus = 'Moving away';
        headingIcon = Icons.trending_up;
        headingColor = AppTheme.warningOrange;
      } else {
        headingStatus = 'In transit';
        headingIcon = Icons.directions_bus;
        headingColor = primaryColor;
      }
    }

    // On-route detection — is the passenger near the bus route?
    bool? isOnRoute;
    if (_myPosition != null && routePoints.isNotEmpty) {
      isOnRoute = _isPositionNearPolyline(
        LatLng(_myPosition!.latitude, _myPosition!.longitude),
        routePoints,
        thresholdMeters: 500,
      );
    }

    if (_followBus && busLatLng != null) {
      _mapController.future.then((ctrl) {
        ctrl.animateCamera(CameraUpdate.newCameraPosition(
          CameraPosition(
            target: busLatLng!,
            zoom: 16,
            bearing: busHeading ?? 0,
          ),
        ));
      });
    }

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: Stack(
        children: [
          GoogleMap(
            mapType: _mapType,
            initialCameraPosition: busLatLng != null
                ? CameraPosition(target: busLatLng!, zoom: 15)
                : _fallback,
            markers: markers,
            polylines: polylines,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            onMapCreated: (ctrl) {
              if (!_mapController.isCompleted) _mapController.complete(ctrl);
            },
            onCameraMoveStarted: () {
              if (_followBus) setState(() => _followBus = false);
            },
          ),

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  _circleButton(Icons.arrow_back, () {
                    Navigator.of(context).pop();
                  }),
                  const Spacer(),
                  _circleButton(
                    _mapType == MapType.normal
                        ? Icons.satellite_alt
                        : Icons.map_outlined,
                    () => setState(() => _mapType =
                        _mapType == MapType.normal
                            ? MapType.satellite
                            : MapType.normal),
                  ),
                  const SizedBox(width: 8),
                  _circleButton(
                    _followBus ? Icons.gps_fixed : Icons.gps_not_fixed,
                    () => setState(() => _followBus = true),
                  ),
                ],
              ),
            ),
          ),

          // Status banner
          if (distKm != null)
            Positioned(
              top: MediaQuery.of(context).padding.top + 60,
              left: 12,
              right: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(16),
                  border:
                      Border.all(color: primaryColor.withValues(alpha: 0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // On-route banner
                    if (isOnRoute != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isOnRoute
                                  ? Icons.check_circle_outline
                                  : Icons.warning_amber_rounded,
                              color: isOnRoute
                                  ? AppTheme.successGreen
                                  : AppTheme.warningOrange,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isOnRoute
                                  ? 'You are on the bus route'
                                  : 'You are not on the bus route',
                              style: TextStyle(
                                color: isOnRoute
                                    ? AppTheme.successGreen
                                    : AppTheme.warningOrange,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(headingIcon, color: headingColor, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          headingStatus,
                          style: TextStyle(
                            color: headingColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _infoChip(
                          Icons.straighten,
                          GeoUtils.formatDistance(distKm),
                          primaryColor,
                        ),
                        Container(
                          width: 1,
                          height: 20,
                          color: Colors.white12,
                        ),
                        _infoChip(
                          Icons.access_time,
                          eta,
                          AppTheme.accentAmber,
                        ),
                        if (busSpeed != null) ...[
                          Container(
                            width: 1,
                            height: 20,
                            color: Colors.white12,
                          ),
                          _infoChip(
                            Icons.speed,
                            '${(busSpeed! * 3.6).toStringAsFixed(0)} km/h',
                            AppTheme.successGreen,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),

          // Collapsible details panel
          DraggableScrollableSheet(
            initialChildSize: 0.22,
            minChildSize: 0.08,
            maxChildSize: 0.55,
            snap: true,
            snapSizes: const [0.08, 0.22, 0.55],
            builder: (ctx, scrollCtrl) {
              return Container(
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                  border:
                      Border.all(color: primaryColor.withValues(alpha: 0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 20,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: ListView(
                  controller: scrollCtrl,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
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
                    const SizedBox(height: 16),
                    vehicleAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => const Text('Failed to load vehicle details.',
                          style: TextStyle(color: Colors.white54)),
                      data: (vehicle) {
                        if (vehicle == null) {
                          return const Text('Vehicle not found',
                              style: TextStyle(color: Colors.white54));
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Bus header
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color:
                                        primaryColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(Icons.directions_bus,
                                      color: primaryColor, size: 28),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        vehicle.busName,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        vehicle.busNumber,
                                        style: const TextStyle(
                                            color: Colors.white54,
                                            fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: vehicle.isActive
                                        ? AppTheme.successGreen
                                            .withValues(alpha: 0.15)
                                        : Colors.grey
                                            .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    vehicle.isActive ? 'LIVE' : 'OFFLINE',
                                    style: TextStyle(
                                      color: vehicle.isActive
                                          ? AppTheme.successGreen
                                          : Colors.grey,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Live metrics
                            liveLocation.when(
                              loading: () => const Text(
                                  'Fetching live data...',
                                  style: TextStyle(
                                      color: Colors.white54, fontSize: 13)),
                              error: (_, __) => const Text(
                                  'Unable to fetch live data',
                                  style: TextStyle(
                                      color: Colors.white54, fontSize: 13)),
                              data: (data) {
                                final speed = data != null
                                    ? ((data['speed'] as num?) ?? 0)
                                        .toDouble()
                                    : 0.0;
                                return Column(
                                  children: [
                                    Row(
                                      children: [
                                        _metricCard(
                                          'Speed',
                                          '${(speed * 3.6).toStringAsFixed(0)} km/h',
                                          Icons.speed,
                                          primaryColor,
                                        ),
                                        const SizedBox(width: 10),
                                        _metricCard(
                                          'Distance',
                                          distKm != null
                                              ? GeoUtils.formatDistance(
                                                  distKm)
                                              : '--',
                                          Icons.straighten,
                                          AppTheme.accentAmber,
                                        ),
                                        const SizedBox(width: 10),
                                        _metricCard(
                                          'ETA',
                                          eta,
                                          Icons.access_time,
                                          AppTheme.successGreen,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    if (distKm != null)
                                      Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: headingColor
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                              color: headingColor
                                                  .withValues(alpha: 0.3)),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(headingIcon,
                                                color: headingColor,
                                                size: 18),
                                            const SizedBox(width: 8),
                                            Text(
                                              headingStatus,
                                              style: TextStyle(
                                                color: headingColor,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            // Vehicle + Route details
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppTheme.darkCard,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _detailRow('Type', vehicle.busType),
                                  _detailRow('Capacity',
                                      '${vehicle.seatCapacity} seats'),
                                  if (vehicle.state != null)
                                    _detailRow(
                                      'Location',
                                      [
                                        vehicle.city,
                                        vehicle.district,
                                        vehicle.state
                                      ]
                                          .where((e) => e != null)
                                          .join(', '),
                                    ),
                                  if (routeData != null) ...[
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 6),
                                      child: Divider(
                                          color: Colors.white12, height: 1),
                                    ),
                                    _detailRow(
                                      'Route',
                                      (routeData!['name'] ?? 'Unknown')
                                          .toString(),
                                    ),
                                    _routeEndpointRow(
                                      'From',
                                      routeData!['startLocation'],
                                      AppTheme.successGreen,
                                    ),
                                    _routeEndpointRow(
                                      'To',
                                      routeData!['endLocation'],
                                      AppTheme.errorRed,
                                    ),
                                    if (routeData!['distanceMeters'] != null &&
                                        (routeData!['distanceMeters'] as num) >
                                            0)
                                      _detailRow(
                                        'Route Dist.',
                                        '${((routeData!['distanceMeters'] as num) / 1000).toStringAsFixed(1)} km',
                                      ),
                                    if (routeData!['stops'] != null)
                                      _detailRow(
                                        'Stops',
                                        '${(routeData!['stops'] as List).length}',
                                      ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: AppTheme.darkSurface.withValues(alpha: 0.9),
      shape: const CircleBorder(),
      elevation: 4,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _metricCard(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(label,
                style:
                    const TextStyle(color: Colors.white54, fontSize: 13)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 13),
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _routeEndpointRow(
      String label, dynamic locationData, Color dotColor) {
    String locationName = 'Unknown';
    if (locationData is Map<String, dynamic>) {
      locationName = (locationData['name'] as String?) ?? 'Unknown';
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(label,
                    style: const TextStyle(
                        color: Colors.white54, fontSize: 13)),
              ],
            ),
          ),
          Expanded(
            child: Text(
              locationName,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 13),
              textAlign: TextAlign.right,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
