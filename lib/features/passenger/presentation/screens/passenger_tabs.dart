import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bustracker/core/theme/app_theme.dart';
import 'package:bustracker/core/constants/app_constants.dart';
import 'package:bustracker/core/utils/geo_utils.dart';
import 'package:bustracker/core/utils/location_permission_helper.dart';
import 'package:bustracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:bustracker/features/passenger/presentation/providers/passenger_providers.dart';
import 'package:bustracker/core/errors/app_exception.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// PASSENGER HOME SCREEN (Map + Overlays)
// Loading indicator is only inside the Nearby Buses widget, not on map.
// My Location FAB is positioned directly above the Nearby Buses panel.
// ═══════════════════════════════════════════════════════════════════════════════

class PassengerHomeScreen extends ConsumerStatefulWidget {
  const PassengerHomeScreen({super.key});

  @override
  ConsumerState<PassengerHomeScreen> createState() =>
      _PassengerHomeScreenState();
}

class _PassengerHomeScreenState extends ConsumerState<PassengerHomeScreen> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  double _searchRadius = 5.0;
  bool _locationGranted = false;
  MapType _mapType = MapType.normal;
  bool _isLoadingLocation = true;
  Position? _currentPosition;

  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(12.9716, 77.5946),
    zoom: 14.0,
  );

  @override
  void initState() {
    super.initState();
    _requestLocationAndMove();
  }

  @override
  void dispose() {
    if (_controller.isCompleted) {
      _controller.future.then((c) => c.dispose());
    }
    super.dispose();
  }

  Future<void> _requestLocationAndMove() async {
    if (!mounted) return;
    setState(() => _isLoadingLocation = true);

    final granted =
        await LocationPermissionHelper.checkAndRequestLocationPermission(
            context);
    if (!mounted) return;

    if (!granted) {
      setState(() {
        _locationGranted = false;
        _isLoadingLocation = false;
      });
      return;
    }

    setState(() => _locationGranted = true);

    // 1. Try last-known position for instant centering
    try {
      final lastPos = await Geolocator.getLastKnownPosition();
      if (lastPos != null && mounted) {
        setState(() => _currentPosition = lastPos);
        ref.read(userPositionProvider.notifier).set(NearbyVehiclesParams(
          latitude: lastPos.latitude,
          longitude: lastPos.longitude,
          radiusKm: _searchRadius,
        ));
        if (_controller.isCompleted) {
          final mapCtrl = await _controller.future;
          if (mounted) {
            await mapCtrl.animateCamera(
              CameraUpdate.newCameraPosition(
                CameraPosition(
                  target: LatLng(lastPos.latitude, lastPos.longitude),
                  zoom: 15.0,
                ),
              ),
            );
          }
        }
      }
    } catch (_) {}

    // 2. Then get high-accuracy position (with timeout)
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      ).timeout(const Duration(seconds: 10));
      if (!mounted) return;

      setState(() {
        _currentPosition = pos;
        _isLoadingLocation = false;
      });

      ref.read(userPositionProvider.notifier).set(NearbyVehiclesParams(
        latitude: pos.latitude,
        longitude: pos.longitude,
        radiusKm: _searchRadius,
      ));

      final mapCtrl = await _controller.future;
      if (!mounted) return;
      await mapCtrl.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(pos.latitude, pos.longitude),
            zoom: 15.0,
          ),
        ),
      );
    } catch (_) {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final nearbyBuses = ref.watch(nearbyVehiclesProvider);

    final Set<Marker> busMarkers = nearbyBuses.maybeWhen(
      data: (vehicles) => vehicles
          .where((v) => v.location != null)
          .map((v) {
            final distance = _currentPosition != null
                ? GeoUtils.haversineDistanceKm(
                    _currentPosition!.latitude,
                    _currentPosition!.longitude,
                    v.location!.latitude,
                    v.location!.longitude,
                  )
                : 0.0;
            return Marker(
              markerId: MarkerId(v.vehicleId),
              position: LatLng(v.location!.latitude, v.location!.longitude),
              infoWindow: InfoWindow(
                title: v.busName,
                snippet:
                    'ETA: ${GeoUtils.estimateEta(distance)} · ${v.busNumber}',
              ),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueAzure),
            );
          })
          .toSet(),
      orElse: () => <Marker>{},
    );

    return Scaffold(
      body: Stack(
        children: [
          // ── 1. Google Map (no loading overlay) ────────────────────────
          GoogleMap(
            mapType: _mapType,
            initialCameraPosition: _initialPosition,
            myLocationEnabled: _locationGranted,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            markers: busMarkers,
            onMapCreated: (GoogleMapController ctrl) {
              _controller.complete(ctrl);
            },
          ),

          // ── 2. Top Search Bar + Radius + Bottom Panel ─────────────────
          SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
              child: Column(
                children: [
                  // Search bar
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.darkSurface.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: primaryColor.withValues(alpha: 0.4),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: primaryColor.withValues(alpha: 0.15),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: primaryColor),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: TextField(
                            style: TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Search bus route or stop...',
                              hintStyle: TextStyle(
                                color: Colors.white38,
                                fontSize: 14,
                              ),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [primaryColor, AppTheme.accentAmber],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.directions_bus,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Radius slider
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.darkSurface.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Scanning Radius',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: primaryColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${_searchRadius.toInt()} km',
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
                          value: _searchRadius,
                          min: 1,
                          max: 50,
                          divisions: 49,
                          onChanged: (v) {
                            setState(() => _searchRadius = v);
                            if (_currentPosition != null) {
                              ref.read(userPositionProvider.notifier).set(
                                  NearbyVehiclesParams(
                                latitude: _currentPosition!.latitude,
                                longitude: _currentPosition!.longitude,
                                radiusKm: v,
                              ));
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // ── Map Type + My Location FABs ────────────────────
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FloatingActionButton.small(
                            heroTag: 'mapTypeFab',
                            onPressed: () => setState(() => _mapType =
                                _mapType == MapType.normal
                                    ? MapType.satellite
                                    : MapType.normal),
                            backgroundColor: AppTheme.darkCard,
                            child: Icon(
                              _mapType == MapType.normal
                                  ? Icons.satellite_alt
                                  : Icons.map_outlined,
                              color: AppTheme.primaryIndigo,
                            ),
                          ),
                          const SizedBox(height: 8),
                          FloatingActionButton.small(
                            heroTag: 'myLocationFab',
                            onPressed: _requestLocationAndMove,
                            backgroundColor: AppTheme.darkCard,
                            child: Icon(
                              Icons.my_location,
                              color: _locationGranted
                                  ? AppTheme.primaryIndigo
                                  : Colors.white54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // ── Bottom Nearby Buses Panel ─────────────────────────
                  Container(
                    margin: const EdgeInsets.only(bottom: 90),
                    decoration: BoxDecoration(
                      color: AppTheme.darkSurface.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: primaryColor.withValues(alpha: 0.2),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 20,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 36,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Loading in widget, not full screen
                            _isLoadingLocation
                                ? const Text(
                                    'Detecting location...',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : nearbyBuses.when(
                                    loading: () => const Text(
                                      'Scanning...',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    error: (_, _) => const Text(
                                      'Error loading',
                                      style:
                                          TextStyle(color: Colors.white54),
                                    ),
                                    data: (vehicles) => Text(
                                      '${vehicles.length} Bus${vehicles.length == 1 ? '' : 'es'} Nearby',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                            TextButton(
                              onPressed: () =>
                                  context.push('/view-all-buses'),
                              child: Text(
                                'View All',
                                style: TextStyle(color: primaryColor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        // Loader only inside the widget
                        if (_isLoadingLocation)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: primaryColor,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Please ensure GPS is enabled',
                                  style: TextStyle(
                                      color: Colors.white38, fontSize: 12),
                                ),
                              ],
                            ),
                          )
                        else
                          nearbyBuses.when(
                            loading: () => const Padding(
                              padding: EdgeInsets.all(16),
                              child: CircularProgressIndicator(),
                            ),
                            error: (e, _) => const Text(
                              'Failed to load nearby buses.',
                              style:
                                  TextStyle(color: Colors.white54),
                            ),
                            data: (vehicles) {
                              if (vehicles.isEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text(
                                    'No buses found in this radius.\nTry increasing the scanning radius.',
                                    style: TextStyle(
                                        color: Colors.white38,
                                        fontSize: 13),
                                    textAlign: TextAlign.center,
                                  ),
                                );
                              }
                              return Column(
                                children: vehicles.take(5).map((v) {
                                  final distance = _currentPosition !=
                                              null &&
                                          v.location != null
                                      ? GeoUtils.haversineDistanceKm(
                                          _currentPosition!.latitude,
                                          _currentPosition!.longitude,
                                          v.location!.latitude,
                                          v.location!.longitude,
                                        )
                                      : 0.0;
                                  final eta =
                                      GeoUtils.estimateEta(distance);
                                  final color = distance < 2
                                      ? AppTheme.successGreen
                                      : distance < 5
                                          ? AppTheme.warningOrange
                                          : Colors.blueAccent;
                                  return _buildBusTile(
                                    v.busName,
                                    '$eta · ${GeoUtils.formatDistance(distance)}',
                                    color,
                                    onTap: () {
                                      context.push(
                                          '/track-bus/${v.vehicleId}');
                                    },
                                  );
                                }).toList(),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBusTile(String name, String status, Color statusColor,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child:
                  Icon(Icons.directions_bus, color: statusColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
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
                        status,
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
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.white30,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// PASSENGER SEARCH SCREEN — Advanced Search & Filtering
// Global search + advanced filters (Location hierarchy, Bus Number, Bus Name)
// ═══════════════════════════════════════════════════════════════════════════════

class PassengerSearchScreen extends ConsumerStatefulWidget {
  const PassengerSearchScreen({super.key});

  @override
  ConsumerState<PassengerSearchScreen> createState() =>
      _PassengerSearchScreenState();
}

class _PassengerSearchScreenState
    extends ConsumerState<PassengerSearchScreen> {
  final _searchController = TextEditingController();
  final _busNumberController = TextEditingController();
  final _busNameController = TextEditingController();
  String? _selectedType;
  bool _showAdvanced = false;

  // Location hierarchy filters
  String? _selectedState;
  final _districtController = TextEditingController();
  final _cityController = TextEditingController();

  // Route filters
  final _routeNameController = TextEditingController();
  final _routeFromController = TextEditingController();
  final _routeToController = TextEditingController();

  _FilterMode _filterMode = _FilterMode.none;

  @override
  void initState() {
    super.initState();
    // Trigger initial search to show all buses on screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _performSearch();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _busNumberController.dispose();
    _busNameController.dispose();
    _districtController.dispose();
    _cityController.dispose();
    _routeNameController.dispose();
    _routeFromController.dispose();
    _routeToController.dispose();
    super.dispose();
  }

  void _performSearch() {
    final globalQuery = _searchController.text.trim();
    final busNum = _busNumberController.text.trim();
    final busName = _busNameController.text.trim();
    final district = _districtController.text.trim();
    final city = _cityController.text.trim();
    final routeName = _routeNameController.text.trim();
    final routeFrom = _routeFromController.text.trim();
    final routeTo = _routeToController.text.trim();

    ref.read(searchParamsProvider.notifier).set(SearchParams(
      globalQuery: globalQuery.isNotEmpty ? globalQuery : null,
      busName: busName.isNotEmpty ? busName : null,
      busType: _selectedType,
      busNumber: busNum.isNotEmpty ? busNum : null,
      state: _selectedState,
      district: district.isNotEmpty ? district : null,
      city: city.isNotEmpty ? city : null,
      routeName: routeName.isNotEmpty ? routeName : null,
      routeFrom: routeFrom.isNotEmpty ? routeFrom : null,
      routeTo: routeTo.isNotEmpty ? routeTo : null,
    ));
  }

  void _clearFilters() {
    _searchController.clear();
    _busNumberController.clear();
    _busNameController.clear();
    _districtController.clear();
    _cityController.clear();
    _routeNameController.clear();
    _routeFromController.clear();
    _routeToController.clear();
    setState(() {
      _selectedType = null;
      _selectedState = null;
      _filterMode = _FilterMode.none;
      _showAdvanced = false;
    });
    ref.read(searchParamsProvider.notifier).set(null);
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final results = ref.watch(searchResultsProvider);

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'Search Buses',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),

            // ── Global Search Bar ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(color: Colors.white),
                onSubmitted: (_) => _performSearch(),
                decoration: InputDecoration(
                  hintText: 'Search bus name, number, route, place...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  filled: true,
                  fillColor: AppTheme.darkCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  prefixIcon: Icon(Icons.search, color: primaryColor),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_searchController.text.isNotEmpty || _showAdvanced)
                        IconButton(
                          icon:
                              const Icon(Icons.clear, color: Colors.white38),
                          onPressed: _clearFilters,
                        ),
                      IconButton(
                        icon: Icon(
                          _showAdvanced
                              ? Icons.filter_list_off
                              : Icons.filter_list,
                          color: _showAdvanced
                              ? primaryColor
                              : Colors.white38,
                        ),
                        onPressed: () =>
                            setState(() => _showAdvanced = !_showAdvanced),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Advanced Filter Panel ─────────────────────────────────────
            if (_showAdvanced) ...[
              const SizedBox(height: 10),
              // Filter mode chips
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _filterModeChip(
                        'Location', Icons.location_on, _FilterMode.location,
                        primaryColor),
                    _filterModeChip(
                        'Bus Number', Icons.pin, _FilterMode.busNumber,
                        primaryColor),
                    _filterModeChip('Bus Name', Icons.directions_bus,
                        _FilterMode.busName, primaryColor),
                    _filterModeChip('Route', Icons.route,
                        _FilterMode.route, primaryColor),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Location filter inputs
              if (_filterMode == _FilterMode.location) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _selectedState,
                        dropdownColor: AppTheme.darkCard,
                        style: const TextStyle(color: Colors.white),
                        isExpanded: true,
                        decoration: InputDecoration(
                          hintText: 'Select State',
                          hintStyle: const TextStyle(color: Colors.white38),
                          filled: true,
                          fillColor: AppTheme.darkCard,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon:
                              Icon(Icons.map, color: primaryColor, size: 20),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                        items: AppConstants.indianStates
                            .map((s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s,
                                      style:
                                          const TextStyle(fontSize: 14)),
                                ))
                            .toList(),
                        onChanged: (val) {
                          setState(() => _selectedState = val);
                          _performSearch();
                        },
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _districtController,
                        style: const TextStyle(color: Colors.white),
                        onSubmitted: (_) => _performSearch(),
                        decoration: InputDecoration(
                          hintText: 'District',
                          hintStyle:
                              const TextStyle(color: Colors.white38),
                          filled: true,
                          fillColor: AppTheme.darkCard,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(Icons.location_city,
                              color: primaryColor, size: 20),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _cityController,
                        style: const TextStyle(color: Colors.white),
                        onSubmitted: (_) => _performSearch(),
                        decoration: InputDecoration(
                          hintText: 'City / Town / Village',
                          hintStyle:
                              const TextStyle(color: Colors.white38),
                          filled: true,
                          fillColor: AppTheme.darkCard,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(Icons.place,
                              color: primaryColor, size: 20),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Bus number filter
              if (_filterMode == _FilterMode.busNumber) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _busNumberController,
                    style: const TextStyle(color: Colors.white),
                    onSubmitted: (_) => _performSearch(),
                    decoration: InputDecoration(
                      hintText: 'Enter bus license plate number...',
                      hintStyle: const TextStyle(color: Colors.white38),
                      filled: true,
                      fillColor: AppTheme.darkCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon:
                          Icon(Icons.pin, color: primaryColor, size: 20),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ],

              // Bus name filter
              if (_filterMode == _FilterMode.busName) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _busNameController,
                    style: const TextStyle(color: Colors.white),
                    onSubmitted: (_) => _performSearch(),
                    decoration: InputDecoration(
                      hintText: 'Enter bus name...',
                      hintStyle: const TextStyle(color: Colors.white38),
                      filled: true,
                      fillColor: AppTheme.darkCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: Icon(Icons.directions_bus,
                          color: primaryColor, size: 20),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ],

              // Route filter
              if (_filterMode == _FilterMode.route) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _routeNameController,
                        style: const TextStyle(color: Colors.white),
                        onSubmitted: (_) => _performSearch(),
                        decoration: InputDecoration(
                          hintText: 'Route name...',
                          hintStyle: const TextStyle(color: Colors.white38),
                          filled: true,
                          fillColor: AppTheme.darkCard,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(Icons.route,
                              color: primaryColor, size: 20),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _routeFromController,
                        style: const TextStyle(color: Colors.white),
                        onSubmitted: (_) => _performSearch(),
                        decoration: InputDecoration(
                          hintText: 'From location...',
                          hintStyle: const TextStyle(color: Colors.white38),
                          filled: true,
                          fillColor: AppTheme.darkCard,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(Icons.trip_origin,
                              color: AppTheme.successGreen, size: 20),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _routeToController,
                        style: const TextStyle(color: Colors.white),
                        onSubmitted: (_) => _performSearch(),
                        decoration: InputDecoration(
                          hintText: 'To location...',
                          hintStyle: const TextStyle(color: Colors.white38),
                          filled: true,
                          fillColor: AppTheme.darkCard,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(Icons.flag,
                              color: AppTheme.errorRed, size: 20),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Apply filters button
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _performSearch,
                    icon: const Icon(Icons.search, size: 18),
                    label: const Text('Apply Filters'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),

            // ── Bus Type Filter Chips ─────────────────────────────────────
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildFilterChip('All', null, primaryColor),
                  ...AppConstants.busTypes.map(
                    (type) => _buildFilterChip(
                      AppConstants.busTypeLabels[type] ?? type,
                      type,
                      primaryColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Results ───────────────────────────────────────────────────
            Expanded(
              child: results.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Text(friendlyErrorMessage(e),
                      style: const TextStyle(color: Colors.white54)),
                ),
                data: (vehicles) {
                  if (vehicles.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off,
                              size: 64,
                              color:
                                  primaryColor.withValues(alpha: 0.5)),
                          const SizedBox(height: 16),
                          const Text(
                            'No buses found',
                            style: TextStyle(
                                color: Colors.white54, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Try a different search term or filter',
                            style: TextStyle(
                                color: Colors.white38, fontSize: 13),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                    itemCount: vehicles.length,
                    itemBuilder: (context, index) {
                      final v = vehicles[index];
                      return GestureDetector(
                        onTap: () =>
                            context.push('/track-bus/${v.vehicleId}'),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: AppTheme.darkCard,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color:
                                    primaryColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.directions_bus,
                                  color: primaryColor),
                            ),
                            title: Text(v.busName,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600)),
                            subtitle: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${v.busNumber} · ${AppConstants.busTypeLabels[v.busType] ?? v.busType} · ${v.seatCapacity} seats',
                                  style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 12),
                                ),
                                if (v.city != null || v.state != null)
                                  Text(
                                    [v.city, v.district, v.state]
                                        .where((e) => e != null)
                                        .join(', '),
                                    style: const TextStyle(
                                        color: Colors.white38,
                                        fontSize: 11),
                                  ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: v.isActive
                                        ? AppTheme.successGreen
                                            .withValues(alpha: 0.15)
                                        : Colors.grey
                                            .withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    v.isActive ? 'Active' : 'Offline',
                                    style: TextStyle(
                                      color: v.isActive
                                          ? AppTheme.successGreen
                                          : Colors.grey,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (v.isActive) ...[
                                  const SizedBox(width: 6),
                                  GestureDetector(
                                    onTap: () =>
                                        context.push('/track-bus/${v.vehicleId}'),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: primaryColor
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.near_me,
                                        color: primaryColor,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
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

  Widget _filterModeChip(
      String label, IconData icon, _FilterMode mode, Color primaryColor) {
    final isSelected = _filterMode == mode;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        avatar: Icon(icon,
            size: 16,
            color: isSelected ? Colors.white : Colors.white54),
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white54,
            fontSize: 12,
          ),
        ),
        selected: isSelected,
        onSelected: (_) {
          setState(() {
            _filterMode = _filterMode == mode ? _FilterMode.none : mode;
          });
        },
        backgroundColor: AppTheme.darkCard,
        selectedColor: primaryColor.withValues(alpha: 0.4),
        checkmarkColor: Colors.white,
        side: BorderSide(
            color: isSelected ? primaryColor : Colors.transparent),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  Widget _buildFilterChip(
      String label, String? type, Color primaryColor) {
    final isSelected = _selectedType == type;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white54,
            fontSize: 12,
          ),
        ),
        selected: isSelected,
        onSelected: (_) {
          setState(() => _selectedType = type);
          _performSearch();
        },
        backgroundColor: AppTheme.darkCard,
        selectedColor: primaryColor.withValues(alpha: 0.3),
        checkmarkColor: Colors.white,
        side: BorderSide(
          color: isSelected ? primaryColor : Colors.transparent,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}

enum _FilterMode { none, location, busNumber, busName, route }

// ═══════════════════════════════════════════════════════════════════════════════
// PASSENGER ALERTS SCREEN — Select Bus First + Distance/Time Alerts
// ═══════════════════════════════════════════════════════════════════════════════

class PassengerAlertsScreen extends ConsumerWidget {
  const PassengerAlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(passengerAlertsProvider);
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alerts',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Get notified when a bus is nearby',
                        style:
                            TextStyle(color: Colors.white54, fontSize: 13),
                      ),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [primaryColor, AppTheme.accentAmber],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: IconButton(
                      onPressed: () =>
                          _showBusSelectionSheet(context, ref),
                      icon: const Icon(Icons.add_alert,
                          color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: alertsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(
                  child: Text(friendlyErrorMessage(e),
                      style: const TextStyle(color: Colors.white54)),
                ),
                data: (alerts) {
                  if (alerts.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_off,
                              size: 64,
                              color: AppTheme.accentAmber
                                  .withValues(alpha: 0.5)),
                          const SizedBox(height: 16),
                          const Text(
                            'No alerts set',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tap + to select a bus and set an alert',
                            style: TextStyle(
                                color: Colors.white54, fontSize: 13),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                    itemCount: alerts.length,
                    itemBuilder: (context, index) {
                      final alert = alerts[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: AppTheme.darkCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: alert.isActive
                                ? AppTheme.accentAmber
                                    .withValues(alpha: 0.3)
                                : Colors.transparent,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppTheme.accentAmber
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                                Icons.notifications_active,
                                color: AppTheme.accentAmber),
                          ),
                          title: Text(
                            alert.busName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Alert when within ${alert.radiusKm.toStringAsFixed(0)} km',
                              style: const TextStyle(
                                  color: Colors.white54, fontSize: 12),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                value: alert.isActive,
                                activeTrackColor: AppTheme.accentAmber,
                                onChanged: (value) {
                                  final user =
                                      ref.read(currentUserProvider);
                                  if (user == null) return;
                                  ref
                                      .read(passengerRepositoryProvider)
                                      .updateAlert(
                                        user.uid,
                                        alert.copyWith(isActive: value),
                                      );
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.white30, size: 20),
                                onPressed: () {
                                  final user =
                                      ref.read(currentUserProvider);
                                  if (user == null) return;
                                  ref
                                      .read(passengerRepositoryProvider)
                                      .deleteAlert(
                                          user.uid, alert.alertId);
                                },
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

  /// Step 1: Bus selection — user must pick a bus first
  void _showBusSelectionSheet(BuildContext context, WidgetRef ref) {
    final busNameCtrl = TextEditingController();
    final busNumberCtrl = TextEditingController();
    final busTypeCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    final routeNameCtrl = TextEditingController();
    final routeFromCtrl = TextEditingController();
    final routeToCtrl = TextEditingController();

    // Filter mode: which filter field is active
    // null = none (just bus name search)
    String? activeFilter;

    List<dynamic> searchResults = [];
    bool isSearching = false;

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
            Future<void> doSearch() async {
              final name = busNameCtrl.text.trim();
              final number = busNumberCtrl.text.trim();
              final type = busTypeCtrl.text.trim();
              final location = locationCtrl.text.trim();
              final rName = routeNameCtrl.text.trim();
              final rFrom = routeFromCtrl.text.trim();
              final rTo = routeToCtrl.text.trim();
              if (name.isEmpty &&
                  number.isEmpty &&
                  type.isEmpty &&
                  location.isEmpty &&
                  rName.isEmpty &&
                  rFrom.isEmpty &&
                  rTo.isEmpty) return;
              setSheetState(() => isSearching = true);
              try {
                final results = await ref
                    .read(passengerRepositoryProvider)
                    .searchVehicles(
                      busName: name.isNotEmpty ? name : null,
                      busNumber: number.isNotEmpty ? number : null,
                      busType: type.isNotEmpty ? type : null,
                      city: location.isNotEmpty ? location : null,
                      routeName: rName.isNotEmpty ? rName : null,
                      routeFrom: rFrom.isNotEmpty ? rFrom : null,
                      routeTo: rTo.isNotEmpty ? rTo : null,
                    );
                setSheetState(() {
                  searchResults = results;
                  isSearching = false;
                });
              } catch (e) {
                setSheetState(() => isSearching = false);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(friendlyErrorMessage(e))),
                  );
                }
              }
            }

            final primaryColor = Theme.of(context).colorScheme.primary;

            // Filter chip data
            final filters = <Map<String, dynamic>>[
              {'key': 'number', 'label': 'Bus Number', 'icon': Icons.confirmation_number_outlined, 'ctrl': busNumberCtrl},
              {'key': 'type', 'label': 'Bus Type', 'icon': Icons.category_outlined, 'ctrl': busTypeCtrl},
              {'key': 'city', 'label': 'City', 'icon': Icons.location_city_outlined, 'ctrl': locationCtrl},
              {'key': 'route', 'label': 'Route Name', 'icon': Icons.route_outlined, 'ctrl': routeNameCtrl},
              {'key': 'from', 'label': 'From', 'icon': Icons.trip_origin, 'ctrl': routeFromCtrl},
              {'key': 'to', 'label': 'To', 'icon': Icons.flag_outlined, 'ctrl': routeToCtrl},
            ];

            // Get active filter controller and hint
            TextEditingController? activeCtrl;
            String activeHint = '';
            IconData activeIcon = Icons.search;
            for (final f in filters) {
              if (f['key'] == activeFilter) {
                activeCtrl = f['ctrl'] as TextEditingController;
                activeHint = 'Filter by ${f['label'].toString().toLowerCase()}...';
                activeIcon = f['icon'] as IconData;
                break;
              }
            }

            return DraggableScrollableSheet(
              initialChildSize: 0.7,
              maxChildSize: 0.9,
              minChildSize: 0.4,
              expand: false,
              builder: (ctx, scrollController) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Column(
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
                        'Select a Bus',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Search and select a bus to set an alert for.',
                        style:
                            TextStyle(color: Colors.white54, fontSize: 13),
                      ),
                      const SizedBox(height: 16),
                      // Primary search field — Bus Name
                      TextField(
                        controller: busNameCtrl,
                        style: const TextStyle(color: Colors.white),
                        onSubmitted: (_) => doSearch(),
                        decoration: InputDecoration(
                          hintText: 'Search by bus name...',
                          hintStyle:
                              const TextStyle(color: Colors.white38),
                          filled: true,
                          fillColor: AppTheme.darkCard,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide.none,
                          ),
                          prefixIcon: Icon(Icons.search,
                              color: primaryColor),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.search,
                                color: Colors.white54),
                            onPressed: doSearch,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // ── Horizontal scrollable filter chips ──
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: filters.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (_, i) {
                            final f = filters[i];
                            final key = f['key'] as String;
                            final isActive = activeFilter == key;
                            final ctrl = f['ctrl'] as TextEditingController;
                            final hasValue = ctrl.text.trim().isNotEmpty;

                            return GestureDetector(
                              onTap: () => setSheetState(() {
                                activeFilter = isActive ? null : key;
                              }),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: isActive
                                      ? primaryColor.withValues(alpha: 0.2)
                                      : hasValue
                                          ? AppTheme.successGreen.withValues(alpha: 0.15)
                                          : AppTheme.darkCard,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: isActive
                                        ? primaryColor
                                        : hasValue
                                            ? AppTheme.successGreen.withValues(alpha: 0.5)
                                            : Colors.white12,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(f['icon'] as IconData,
                                        size: 14,
                                        color: isActive
                                            ? primaryColor
                                            : hasValue
                                                ? AppTheme.successGreen
                                                : Colors.white54),
                                    const SizedBox(width: 6),
                                    Text(
                                      hasValue
                                          ? '${f['label']}: ${ctrl.text.trim()}'
                                          : f['label'] as String,
                                      style: TextStyle(
                                        color: isActive
                                            ? primaryColor
                                            : hasValue
                                                ? AppTheme.successGreen
                                                : Colors.white54,
                                        fontSize: 12,
                                        fontWeight: isActive || hasValue
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    if (hasValue) ...[
                                      const SizedBox(width: 4),
                                      GestureDetector(
                                        onTap: () {
                                          ctrl.clear();
                                          setSheetState(() {});
                                        },
                                        child: Icon(Icons.close,
                                            size: 14, color: Colors.white38),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // ── Active filter input field ──
                      if (activeFilter != null && activeCtrl != null) ...[
                        const SizedBox(height: 10),
                        TextField(
                          controller: activeCtrl,
                          autofocus: true,
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          onSubmitted: (_) {
                            setSheetState(() => activeFilter = null);
                            doSearch();
                          },
                          decoration: InputDecoration(
                            hintText: activeHint,
                            hintStyle: const TextStyle(
                                color: Colors.white38, fontSize: 13),
                            filled: true,
                            fillColor: AppTheme.darkCard,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide.none,
                            ),
                            prefixIcon: Icon(activeIcon,
                                color: primaryColor, size: 18),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.check, color: Colors.white54, size: 18),
                              onPressed: () {
                                setSheetState(() => activeFilter = null);
                                doSearch();
                              },
                            ),
                            isDense: true,
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      if (isSearching)
                        const Center(
                            child: CircularProgressIndicator()),
                      if (!isSearching && searchResults.isEmpty)
                        const Expanded(
                          child: Center(
                            child: Text(
                              'Search for a bus to get started',
                              style: TextStyle(
                                  color: Colors.white38, fontSize: 13),
                            ),
                          ),
                        ),
                      if (!isSearching && searchResults.isNotEmpty)
                        Expanded(
                          child: ListView.builder(
                            controller: scrollController,
                            itemCount: searchResults.length,
                            itemBuilder: (ctx, index) {
                              final v = searchResults[index];
                              return ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary
                                        .withValues(alpha: 0.15),
                                    borderRadius:
                                        BorderRadius.circular(10),
                                  ),
                                  child: Icon(Icons.directions_bus,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary),
                                ),
                                title: Text(v.busName,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w600)),
                                subtitle: Text(
                                  '${v.busNumber} · ${v.busType}',
                                  style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 12),
                                ),
                                trailing: const Icon(
                                    Icons.chevron_right,
                                    color: Colors.white30),
                                onTap: () {
                                  Navigator.pop(ctx);
                                  _showAlertConfigSheet(
                                    context,
                                    ref,
                                    v.vehicleId,
                                    v.busName,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  /// Step 2: Configure alert radius
  void _showAlertConfigSheet(BuildContext context, WidgetRef ref,
      String vehicleId, String busName) {
    double alertRadius = AppConstants.defaultAlertRadiusKm;
    final primaryColor = Theme.of(context).colorScheme.primary;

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
                    'Configure Alert',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Bus preview widget
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCard,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.directions_bus, color: primaryColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            busName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const Icon(Icons.check_circle,
                            color: AppTheme.successGreen, size: 20),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Notify me when this bus is within:',
                    style:
                        TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Alert Radius',
                          style: TextStyle(color: Colors.white70)),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${alertRadius.toStringAsFixed(0)} km',
                          style: TextStyle(
                            color: primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: alertRadius,
                    min: AppConstants.minAlertRadiusKm,
                    max: 20,
                    divisions: 39,
                    onChanged: (v) =>
                        setSheetState(() => alertRadius = v),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final user = ref.read(currentUserProvider);
                        if (user == null) return;
                        await ref
                            .read(passengerRepositoryProvider)
                            .createAlert(
                              userId: user.uid,
                              vehicleId: vehicleId,
                              busName: busName,
                              radiusKm: alertRadius,
                            );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      icon: const Icon(Icons.notifications_active),
                      label: const Text('Set Alert'),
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
}

// ═══════════════════════════════════════════════════════════════════════════════
// PASSENGER PROFILE SCREEN — View + Edit Profile
// ═══════════════════════════════════════════════════════════════════════════════

class PassengerProfileScreen extends ConsumerWidget {
  const PassengerProfileScreen({super.key});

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
              CircleAvatar(
                radius: 45,
                backgroundColor: primaryColor.withValues(alpha: 0.2),
                child: const Icon(Icons.person,
                    size: 45, color: Colors.white70),
              ),
              const SizedBox(height: 16),
              Text(
                user?.displayName ?? 'Passenger',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                user?.email ?? '',
                style:
                    const TextStyle(color: Colors.white54, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.successGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'PASSENGER',
                  style: TextStyle(
                    color: AppTheme.successGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Edit profile button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _showEditProfileSheet(context, ref, user),
                  icon: Icon(Icons.edit, color: primaryColor, size: 18),
                  label: Text('Edit Profile',
                      style: TextStyle(color: primaryColor)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(
                        color: primaryColor.withValues(alpha: 0.5)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Account info card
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
                    _infoRow('Name', user?.displayName ?? 'Not set'),
                    _infoRow('Mobile', user?.mobileNumber ?? 'Not set'),
                    _infoRow('Role', 'Passenger'),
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
                  icon: const Icon(Icons.logout,
                      color: AppTheme.errorRed),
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

  void _showEditProfileSheet(
      BuildContext context, WidgetRef ref, dynamic user) {
    final nameCtrl =
        TextEditingController(text: user?.displayName ?? '');
    final mobileCtrl =
        TextEditingController(text: user?.mobileNumber ?? '');
    bool isSaving = false;
    final primaryColor = Theme.of(context).colorScheme.primary;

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
                    'Edit Profile',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: nameCtrl,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Display Name',
                      labelStyle:
                          const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: AppTheme.darkCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon:
                          Icon(Icons.person, color: primaryColor),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: mobileCtrl,
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Mobile Number',
                      labelStyle:
                          const TextStyle(color: Colors.white54),
                      filled: true,
                      fillColor: AppTheme.darkCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon:
                          Icon(Icons.phone, color: primaryColor),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              setSheetState(() => isSaving = true);
                              try {
                                await FirebaseFirestore.instance
                                    .collection('users')
                                    .doc(user?.uid)
                                    .update({
                                  'displayName': nameCtrl.text.trim(),
                                  'mobileNumber':
                                      mobileCtrl.text.trim(),
                                });
                                ref.invalidate(authStateProvider);
                                if (ctx.mounted) Navigator.pop(ctx);
                              } catch (e) {
                                setSheetState(() => isSaving = false);
                                if (ctx.mounted) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(
                                        content: Text(friendlyErrorMessage(e))),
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

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  color: Colors.white54, fontSize: 13)),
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
