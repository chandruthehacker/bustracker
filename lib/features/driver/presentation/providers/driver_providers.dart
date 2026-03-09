import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:bustracker/core/constants/app_constants.dart';
import 'package:bustracker/core/errors/app_exception.dart';
import 'package:bustracker/core/utils/geo_utils.dart';
import 'package:bustracker/di/service_providers.dart';
import 'package:bustracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:bustracker/features/driver/data/repositories/driver_repository_impl.dart';
import 'package:bustracker/features/driver/domain/entities/vehicle.dart';
import 'package:bustracker/features/driver/domain/entities/route.dart';
import 'package:bustracker/features/driver/domain/entities/trip.dart';
import 'package:bustracker/features/driver/domain/repositories/driver_repository.dart';

// ═══════════════════════════════════════════════════════════
// REPOSITORY PROVIDER
// ═══════════════════════════════════════════════════════════

final driverRepositoryProvider = Provider<DriverRepository>((ref) {
  return DriverRepositoryImpl(
    firestoreService: ref.watch(firestoreServiceProvider),
    realtimeDbService: ref.watch(realtimeDbServiceProvider),
  );
});

// ═══════════════════════════════════════════════════════════
// VEHICLE PROVIDER
// ═══════════════════════════════════════════════════════════

/// Stream the current driver's vehicle document
final driverVehicleProvider = StreamProvider<VehicleEntity?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null || user.vehicleId == null) return Stream.value(null);
  return ref.watch(driverRepositoryProvider).watchVehicle(user.vehicleId!);
});

// ═══════════════════════════════════════════════════════════
// ROUTES PROVIDER
// ═══════════════════════════════════════════════════════════

/// Stream the current driver's saved routes
final driverRoutesProvider = StreamProvider<List<RouteEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.watch(driverRepositoryProvider).watchDriverRoutes(user.uid);
});

// ═══════════════════════════════════════════════════════════
// ACTIVE TRIP PROVIDER
// ═══════════════════════════════════════════════════════════

/// Stream the current driver's active/paused trip
final activeTripProvider = StreamProvider<TripEntity?>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(null);
  return ref.watch(driverRepositoryProvider).watchActiveTrip(user.uid);
});

// ═══════════════════════════════════════════════════════════
// TRIP CONTROLLER (NotifierProvider)
// ═══════════════════════════════════════════════════════════

class TripControllerState {
  final bool isLoading;
  final String? startingRouteId; // track which route is starting
  final String? error;
  final bool isTracking;
  final Position? lastPosition;
  final bool autoCompleted;

  const TripControllerState({
    this.isLoading = false,
    this.startingRouteId,
    this.error,
    this.isTracking = false,
    this.lastPosition,
    this.autoCompleted = false,
  });

  TripControllerState copyWith({
    bool? isLoading,
    String? startingRouteId,
    String? error,
    bool? isTracking,
    Position? lastPosition,
    bool? autoCompleted,
  }) {
    return TripControllerState(
      isLoading: isLoading ?? this.isLoading,
      startingRouteId: startingRouteId,
      error: error,
      isTracking: isTracking ?? this.isTracking,
      lastPosition: lastPosition ?? this.lastPosition,
      autoCompleted: autoCompleted ?? this.autoCompleted,
    );
  }
}

class TripController extends Notifier<TripControllerState> {
  StreamSubscription<Position>? _gpsSubscription;
  DateTime? _lastGeohashUpdate;

  /// Route end location for auto-completion
  double? _routeEndLat;
  double? _routeEndLng;

  DriverRepository get _repo => ref.read(driverRepositoryProvider);

  @override
  TripControllerState build() {
    // Cleanup GPS subscription when provider is disposed
    ref.onDispose(() {
      _gpsSubscription?.cancel();
    });
    return const TripControllerState();
  }

  /// Start a new trip
  Future<void> startTrip({
    required String routeId,
    required String vehicleId,
  }) async {
    state = state.copyWith(isLoading: true, startingRouteId: routeId, error: null, autoCompleted: false);

    try {
      final user = ref.read(currentUserProvider);
      if (user == null) throw Exception('Not authenticated');

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      // Fetch route end location for auto-completion
      final routes = await _repo.getDriverRoutes(user.uid);
      final route = routes.where((r) => r.routeId == routeId).firstOrNull;
      if (route != null) {
        _routeEndLat = route.endLocation.latitude;
        _routeEndLng = route.endLocation.longitude;
      }

      // Start the trip (validates proximity to route start)
      final trip = await _repo.startTrip(
        routeId: routeId,
        vehicleId: vehicleId,
        driverId: user.uid,
        startLat: position.latitude,
        startLng: position.longitude,
      );

      // Begin GPS streaming
      _startGpsStream(
        vehicleId: vehicleId,
        driverId: user.uid,
        tripId: trip.tripId,
      );

      // Fire a local notification about trip start
      try {
        final notifService = ref.read(notificationServiceProvider);
        final routeName = route?.name ?? 'Route';
        await notifService.showTripNotification(
          title: 'Trip Started',
          body: 'You have started a trip on $routeName.',
        );
      } catch (_) {}

      state = state.copyWith(
        isLoading: false,
        isTracking: true,
        lastPosition: position,
      );
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: friendlyErrorMessage(e));
    }
  }

  /// Pause the current trip
  Future<void> pauseTrip(String tripId, String vehicleId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      _gpsSubscription?.cancel();
      await _repo.pauseTrip(tripId);
      await _repo.stopPublishing(vehicleId);
      state = state.copyWith(isLoading: false, isTracking: false);
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: friendlyErrorMessage(e));
    }
  }

  /// Resume a paused trip
  Future<void> resumeTrip({
    required String tripId,
    required String vehicleId,
    required String driverId,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repo.resumeTrip(tripId);
      _startGpsStream(
        vehicleId: vehicleId,
        driverId: driverId,
        tripId: tripId,
      );
      state = state.copyWith(isLoading: false, isTracking: true);
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: friendlyErrorMessage(e));
    }
  }

  /// End the trip completely
  Future<void> endTrip(String tripId, String vehicleId) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      _gpsSubscription?.cancel();
      await _repo.endTrip(tripId, vehicleId);
      state = const TripControllerState(); // Reset
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, error: e.message);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: friendlyErrorMessage(e));
    }
  }

  // ── Private: GPS stream ─────────────────────────────────────

  void _startGpsStream({
    required String vehicleId,
    required String driverId,
    required String tripId,
  }) {
    _gpsSubscription?.cancel();
    _lastGeohashUpdate = null;

    final locationService = ref.read(locationServiceProvider);

    _gpsSubscription = locationService
        .getPositionStream(
      intervalMs: AppConstants.gpsUpdateIntervalMs,
      distanceFilter: 10.0,
    )
        .listen((position) async {
      state = state.copyWith(lastPosition: position);

      // Always write to RTDB (fast, cheap) — swallow errors to keep stream alive
      try {
        await ref.read(realtimeDbServiceProvider).updateLiveLocation(
              vehicleId: vehicleId,
              driverId: driverId,
              tripId: tripId,
              latitude: position.latitude,
              longitude: position.longitude,
              heading: position.heading,
              speed: position.speed,
            );
      } catch (_) {
        // RTDB write failed — logged inside service, keep streaming
      }

      // Throttle Firestore geohash updates (every 30 seconds)
      final now = DateTime.now();
      if (_lastGeohashUpdate == null ||
          now.difference(_lastGeohashUpdate!).inSeconds >=
              AppConstants.geohashUpdateThrottleSec) {
        _lastGeohashUpdate = now;
        await _repo.publishLocation(
          vehicleId: vehicleId,
          driverId: driverId,
          tripId: tripId,
          latitude: position.latitude,
          longitude: position.longitude,
          heading: position.heading,
          speed: position.speed,
        );
      }

      // ── Auto-complete trip when near destination ──
      if (_routeEndLat != null && _routeEndLng != null) {
        final distanceToEnd = GeoUtils.haversineDistanceMeters(
          position.latitude,
          position.longitude,
          _routeEndLat!,
          _routeEndLng!,
        );
        if (distanceToEnd <= AppConstants.tripEndProximityMeters) {
          // Auto-end the trip
          _gpsSubscription?.cancel();
          await _repo.endTrip(tripId, vehicleId);
          _routeEndLat = null;
          _routeEndLng = null;
          // Fire a local notification about trip auto-completion
          try {
            final notifService = ref.read(notificationServiceProvider);
            await notifService.showTripNotification(
              title: 'Trip Completed',
              body: 'Your trip was automatically completed — you have reached the destination.',
            );
          } catch (_) {}
          state = const TripControllerState(autoCompleted: true);
        }
      }
    }, onError: (error) {
      debugPrint('GPS stream error: $error');
      state = state.copyWith(
        isLoading: false,
        error: 'Location permission denied. Please enable location access.',
      );
    });
  }
}

final tripControllerProvider =
    NotifierProvider<TripController, TripControllerState>(TripController.new);
