import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bustracker/core/constants/app_constants.dart';
import 'package:bustracker/core/utils/geo_utils.dart';
import 'package:bustracker/di/service_providers.dart';
import 'package:bustracker/features/auth/presentation/providers/auth_providers.dart';
import 'package:bustracker/features/driver/domain/entities/vehicle.dart';
import 'package:bustracker/features/passenger/data/repositories/passenger_repository_impl.dart';
import 'package:bustracker/features/passenger/domain/entities/alert.dart';
import 'package:bustracker/features/passenger/domain/repositories/passenger_repository.dart';

// ═══════════════════════════════════════════════════════════
// REPOSITORY PROVIDER
// ═══════════════════════════════════════════════════════════

final passengerRepositoryProvider = Provider<PassengerRepository>((ref) {
  return PassengerRepositoryImpl(
    firestoreService: ref.watch(firestoreServiceProvider),
    realtimeDbService: ref.watch(realtimeDbServiceProvider),
  );
});

// ═══════════════════════════════════════════════════════════
// SEARCH RADIUS (Notifier-based for Riverpod 3)
// ═══════════════════════════════════════════════════════════

class SearchRadiusNotifier extends Notifier<double> {
  @override
  double build() => AppConstants.defaultSearchRadiusKm;

  void set(double value) => state = value;
}

final searchRadiusProvider =
    NotifierProvider<SearchRadiusNotifier, double>(SearchRadiusNotifier.new);

// ═══════════════════════════════════════════════════════════
// NEARBY VEHICLES
// ═══════════════════════════════════════════════════════════

/// Params for nearby vehicle query
class NearbyVehiclesParams {
  final double latitude;
  final double longitude;
  final double radiusKm;

  const NearbyVehiclesParams({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
  });
}

/// Nullable position state — null when location not yet acquired
class UserPositionNotifier extends Notifier<NearbyVehiclesParams?> {
  @override
  NearbyVehiclesParams? build() => null;

  void set(NearbyVehiclesParams? value) => state = value;
}

final userPositionProvider =
    NotifierProvider<UserPositionNotifier, NearbyVehiclesParams?>(
        UserPositionNotifier.new);

/// Stream nearby vehicles based on current user position and radius
final nearbyVehiclesProvider = StreamProvider<List<VehicleEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  final position = ref.watch(userPositionProvider);
  if (position == null) return Stream.value([]);

  return ref.watch(passengerRepositoryProvider).watchNearbyVehicles(
        latitude: position.latitude,
        longitude: position.longitude,
        radiusKm: position.radiusKm,
      );
});

// ═══════════════════════════════════════════════════════════
// SEARCH RESULTS
// ═══════════════════════════════════════════════════════════

class SearchParams {
  final String? busName;
  final String? busType;
  final String? busNumber;
  final String? state;
  final String? district;
  final String? city;
  final String? globalQuery;
  final String? routeName;
  final String? routeFrom;
  final String? routeTo;

  const SearchParams({
    this.busName,
    this.busType,
    this.busNumber,
    this.state,
    this.district,
    this.city,
    this.globalQuery,
    this.routeName,
    this.routeFrom,
    this.routeTo,
  });
}

class SearchParamsNotifier extends Notifier<SearchParams?> {
  @override
  SearchParams? build() => null;

  void set(SearchParams? value) => state = value;
}

final searchParamsProvider =
    NotifierProvider<SearchParamsNotifier, SearchParams?>(
        SearchParamsNotifier.new);

final searchResultsProvider = FutureProvider<List<VehicleEntity>>((ref) async {
  final params = ref.watch(searchParamsProvider);
  if (params == null) return [];

  // Use global query to search across name and number
  final effectiveName = params.globalQuery ?? params.busName;
  final effectiveNumber = params.globalQuery != null && params.busNumber == null
      ? params.globalQuery
      : params.busNumber;

  return ref.read(passengerRepositoryProvider).searchVehicles(
        busName: effectiveName,
        busType: params.busType,
        busNumber: effectiveNumber,
        state: params.state,
        district: params.district,
        city: params.city,
        routeName: params.routeName,
        routeFrom: params.routeFrom,
        routeTo: params.routeTo,
      );
});

// ═══════════════════════════════════════════════════════════
// LIVE VEHICLE TRACKING
// ═══════════════════════════════════════════════════════════

/// Currently selected vehicle for tracking
class SelectedVehicleIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? value) => state = value;
}

final selectedVehicleIdProvider =
    NotifierProvider<SelectedVehicleIdNotifier, String?>(
        SelectedVehicleIdNotifier.new);

/// Live location stream for selected vehicle
final liveVehicleLocationProvider =
    StreamProvider<Map<String, dynamic>?>((ref) {
  final vehicleId = ref.watch(selectedVehicleIdProvider);
  if (vehicleId == null) return Stream.value(null);
  return ref.watch(passengerRepositoryProvider).watchVehicleLocation(vehicleId);
});

// ═══════════════════════════════════════════════════════════
// ALERTS
// ═══════════════════════════════════════════════════════════

final passengerAlertsProvider = StreamProvider<List<AlertEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.watch(passengerRepositoryProvider).watchAlerts(user.uid);
});

// ═══════════════════════════════════════════════════════════
// VEHICLE DETAILS (for tracking page)
// ═══════════════════════════════════════════════════════════

final vehicleDetailsProvider =
    FutureProvider.family<VehicleEntity?, String>((ref, vehicleId) async {
  return ref.read(passengerRepositoryProvider).getVehicle(vehicleId);
});

/// Route details for tracking page
final routeDetailsProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((ref, routeId) async {
  return ref.read(passengerRepositoryProvider).getRoute(routeId);
});

// ═══════════════════════════════════════════════════════════
// BUS ALERT MONITOR
// ═══════════════════════════════════════════════════════════

/// Monitors active alerts and fires local notifications when a bus enters
/// the alert radius for the passenger's current position.
class BusAlertMonitor extends Notifier<void> {
  Timer? _timer;
  final Set<String> _notifiedVehicleIds = {};

  @override
  void build() {
    ref.onDispose(() => _timer?.cancel());
  }

  /// Start polling once every 30 seconds.
  void start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _check());
    // Also do an immediate check.
    _check();
  }

  void stop() {
    _timer?.cancel();
  }

  Future<void> _check() async {
    final position = ref.read(userPositionProvider);
    if (position == null) return;

    final alerts = ref.read(passengerAlertsProvider).value;
    if (alerts == null || alerts.isEmpty) return;

    final activeAlerts = alerts.where((a) => a.isActive).toList();
    if (activeAlerts.isEmpty) return;

    final notifService = ref.read(notificationServiceProvider);
    final repo = ref.read(passengerRepositoryProvider);

    for (final alert in activeAlerts) {
      // Get live location for this bus
      try {
        final loc = await repo.getVehicleLocation(alert.vehicleId);
        if (loc == null) continue;
        final busLat = (loc['latitude'] as num?)?.toDouble();
        final busLng = (loc['longitude'] as num?)?.toDouble();
        if (busLat == null || busLng == null) continue;

        final distKm = GeoUtils.haversineDistanceKm(
          position.latitude,
          position.longitude,
          busLat,
          busLng,
        );

        if (distKm <= alert.radiusKm) {
          // Only notify once per vehicle until it leaves and re-enters
          if (!_notifiedVehicleIds.contains(alert.vehicleId)) {
            _notifiedVehicleIds.add(alert.vehicleId);
            await notifService.showBusAlert(
              title: '${alert.busName} is nearby!',
              body:
                  'The bus is approximately ${distKm.toStringAsFixed(1)} km away from you.',
              payload: alert.vehicleId,
            );
          }
        } else {
          // Bus left the radius — allow re-notification on next approach
          _notifiedVehicleIds.remove(alert.vehicleId);
        }
      } catch (_) {
        // Ignore errors for individual alerts
      }
    }
  }
}

final busAlertMonitorProvider =
    NotifierProvider<BusAlertMonitor, void>(BusAlertMonitor.new);
