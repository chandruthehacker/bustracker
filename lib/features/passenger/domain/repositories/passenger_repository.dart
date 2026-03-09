import 'package:bustracker/features/driver/domain/entities/vehicle.dart';
import 'package:bustracker/features/passenger/domain/entities/alert.dart';

/// Abstract contract for passenger data operations.
abstract class PassengerRepository {
  // ── Nearby Buses ──
  /// Get active vehicles within a radius (km) of a location.
  /// Uses Firestore geohash queries via GeoFlutterFire.
  Stream<List<VehicleEntity>> watchNearbyVehicles({
    required double latitude,
    required double longitude,
    required double radiusKm,
  });

  // ── Search ──
  Future<List<VehicleEntity>> searchVehicles({
    String? busName,
    String? busType,
    String? busNumber,
    String? city,
    String? state,
    String? district,
    String? routeName,
    String? routeFrom,
    String? routeTo,
  });

  // ── Live Location ──
  Stream<Map<String, dynamic>?> watchVehicleLocation(String vehicleId);
  Future<Map<String, dynamic>?> getVehicleLocation(String vehicleId);

  // ── Vehicle & Route Details ──
  Future<VehicleEntity?> getVehicle(String vehicleId);
  Future<Map<String, dynamic>?> getRoute(String routeId);

  // ── Alerts ──
  Future<List<AlertEntity>> getAlerts(String userId);
  Stream<List<AlertEntity>> watchAlerts(String userId);
  Future<AlertEntity> createAlert({
    required String userId,
    required String vehicleId,
    required String busName,
    required double radiusKm,
  });
  Future<void> updateAlert(String userId, AlertEntity alert);
  Future<void> deleteAlert(String userId, String alertId);
}
