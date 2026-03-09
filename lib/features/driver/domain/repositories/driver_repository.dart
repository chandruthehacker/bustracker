import 'package:bustracker/features/driver/domain/entities/vehicle.dart';
import 'package:bustracker/features/driver/domain/entities/route.dart';
import 'package:bustracker/features/driver/domain/entities/trip.dart';

/// Abstract contract for driver data operations.
///
/// Covers route management, trip lifecycle, and vehicle updates.
abstract class DriverRepository {
  // ── Vehicle ──
  Future<VehicleEntity?> getVehicle(String vehicleId);
  Stream<VehicleEntity?> watchVehicle(String vehicleId);
  Future<void> updateVehicle(VehicleEntity vehicle);

  // ── Routes ──
  Future<List<RouteEntity>> getDriverRoutes(String driverId);
  Stream<List<RouteEntity>> watchDriverRoutes(String driverId);
  Future<RouteEntity> createRoute(RouteEntity route);
  Future<void> updateRoute(RouteEntity route);
  Future<void> deleteRoute(String routeId);

  // ── Trips ──
  Future<TripEntity> startTrip({
    required String routeId,
    required String vehicleId,
    required String driverId,
    required double startLat,
    required double startLng,
  });
  Future<void> pauseTrip(String tripId);
  Future<void> resumeTrip(String tripId);
  Future<void> endTrip(String tripId, String vehicleId);
  Future<TripEntity?> getActiveTrip(String driverId);
  Stream<TripEntity?> watchActiveTrip(String driverId);
  Future<List<TripEntity>> getTripHistory(String driverId, {int limit = 20});

  // ── Live Location ──
  Future<void> publishLocation({
    required String vehicleId,
    required String driverId,
    required String tripId,
    required double latitude,
    required double longitude,
    required double heading,
    required double speed,
  });
  Future<void> stopPublishing(String vehicleId);

  // ── User Profile ──
  Future<void> updateUserProfile(String uid, Map<String, dynamic> data);
}
