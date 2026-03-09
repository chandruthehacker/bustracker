import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bustracker/core/constants/firebase_constants.dart';
import 'package:bustracker/core/utils/geo_utils.dart';
import 'package:bustracker/core/utils/location_point.dart';
import 'package:bustracker/services/firestore_service.dart';
import 'package:bustracker/services/realtime_db_service.dart';
import 'package:bustracker/features/driver/domain/entities/vehicle.dart';
import 'package:bustracker/features/passenger/domain/entities/alert.dart';
import 'package:bustracker/features/passenger/domain/repositories/passenger_repository.dart';

class PassengerRepositoryImpl implements PassengerRepository {
  final FirestoreService _firestoreService;
  final RealtimeDbService _realtimeDbService;

  PassengerRepositoryImpl({
    required FirestoreService firestoreService,
    required RealtimeDbService realtimeDbService,
  })  : _firestoreService = firestoreService,
        _realtimeDbService = realtimeDbService;

  // ═══════════════════════════════════════════════════════════
  // NEARBY VEHICLES (Geohash-based query)
  // ═══════════════════════════════════════════════════════════

  @override
  Stream<List<VehicleEntity>> watchNearbyVehicles({
    required double latitude,
    required double longitude,
    required double radiusKm,
  }) {
    // Query all active vehicles and filter by distance client-side
    // For production scale, use GeoFlutterFire for proper geohash range queries
    return _firestoreService.vehiclesRef
        .where(FirebaseConstants.fieldIsActive, isEqualTo: true)
        .limit(100) // Cap for performance
        .snapshots()
        .map((snapshot) {
      final vehicles = <VehicleEntity>[];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final vehicle = _vehicleFromDoc(data);
        
        // Client-side distance filter
        if (vehicle.location != null) {
          final distance = GeoUtils.haversineDistanceKm(
            latitude,
            longitude,
            vehicle.location!.latitude,
            vehicle.location!.longitude,
          );
          if (distance <= radiusKm) {
            vehicles.add(vehicle);
          }
        }
      }
      return vehicles;
    });
  }

  // ═══════════════════════════════════════════════════════════
  // SEARCH
  // ═══════════════════════════════════════════════════════════

  @override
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
  }) async {
    // If route-level filters are provided, query routes first
    Set<String>? routeVehicleIds;
    if ((routeName != null && routeName.isNotEmpty) ||
        (routeFrom != null && routeFrom.isNotEmpty) ||
        (routeTo != null && routeTo.isNotEmpty)) {
      routeVehicleIds = await _findVehicleIdsByRoute(
        routeName: routeName,
        routeFrom: routeFrom,
        routeTo: routeTo,
      );
      if (routeVehicleIds.isEmpty) return [];
    }

    Query<Map<String, dynamic>> query = _firestoreService.vehiclesRef;

    if (busType != null && busType.isNotEmpty) {
      query = query.where(FirebaseConstants.fieldBusType, isEqualTo: busType);
    }

    if (state != null && state.isNotEmpty) {
      query = query.where('state', isEqualTo: state);
    }

    final snapshot = await query.limit(50).get();
    var results = snapshot.docs.map((d) => _vehicleFromDoc(d.data())).toList();

    // Filter by route-matched vehicle IDs
    if (routeVehicleIds != null) {
      results = results
          .where((v) => routeVehicleIds!.contains(v.vehicleId))
          .toList();
    }

    // Client-side filtering for text search (Firestore doesn't support LIKE)
    if (busName != null && busName.isNotEmpty) {
      final lower = busName.toLowerCase();
      results = results
          .where((v) => v.busName.toLowerCase().contains(lower))
          .toList();
    }

    if (busNumber != null && busNumber.isNotEmpty) {
      final lower = busNumber.toLowerCase();
      results = results
          .where((v) => v.busNumber.toLowerCase().contains(lower))
          .toList();
    }

    if (district != null && district.isNotEmpty) {
      final lower = district.toLowerCase();
      results = results
          .where((v) =>
              v.district != null && v.district!.toLowerCase().contains(lower))
          .toList();
    }

    if (city != null && city.isNotEmpty) {
      final lower = city.toLowerCase();
      results = results
          .where(
              (v) => v.city != null && v.city!.toLowerCase().contains(lower))
          .toList();
    }

    return results;
  }

  /// Query routes collection and return matching vehicleIds.
  Future<Set<String>> _findVehicleIdsByRoute({
    String? routeName,
    String? routeFrom,
    String? routeTo,
  }) async {
    final snapshot = await _firestoreService.routesRef.limit(100).get();
    final vehicleIds = <String>{};

    for (final doc in snapshot.docs) {
      final data = doc.data();
      bool matches = true;

      if (routeName != null && routeName.isNotEmpty) {
        final name = (data['name'] as String? ?? '').toLowerCase();
        if (!name.contains(routeName.toLowerCase())) matches = false;
      }

      if (matches && routeFrom != null && routeFrom.isNotEmpty) {
        final startLoc = data['startLocation'] as Map<String, dynamic>?;
        final startName =
            (startLoc?['name'] as String? ?? '').toLowerCase();
        if (!startName.contains(routeFrom.toLowerCase())) matches = false;
      }

      if (matches && routeTo != null && routeTo.isNotEmpty) {
        final endLoc = data['endLocation'] as Map<String, dynamic>?;
        final endName = (endLoc?['name'] as String? ?? '').toLowerCase();
        if (!endName.contains(routeTo.toLowerCase())) matches = false;
      }

      if (matches) {
        final vehicleId = data['vehicleId'] as String?;
        if (vehicleId != null) vehicleIds.add(vehicleId);
      }
    }

    return vehicleIds;
  }

  // ═══════════════════════════════════════════════════════════
  // LIVE LOCATION
  // ═══════════════════════════════════════════════════════════

  @override
  Stream<Map<String, dynamic>?> watchVehicleLocation(String vehicleId) {
    return _realtimeDbService.watchVehicleLocation(vehicleId);
  }

  @override
  Future<Map<String, dynamic>?> getVehicleLocation(String vehicleId) {
    return _realtimeDbService.getVehicleLocation(vehicleId);
  }

  // ═══════════════════════════════════════════════════════════
  // VEHICLE & ROUTE DETAILS
  // ═══════════════════════════════════════════════════════════

  @override
  Future<VehicleEntity?> getVehicle(String vehicleId) async {
    final doc = await _firestoreService.getDocument(
      FirebaseConstants.vehiclesCollection,
      vehicleId,
    );
    if (!doc.exists || doc.data() == null) return null;
    return _vehicleFromDoc(doc.data()!);
  }

  @override
  Future<Map<String, dynamic>?> getRoute(String routeId) async {
    final doc = await _firestoreService.getDocument(
      FirebaseConstants.routesCollection,
      routeId,
    );
    if (!doc.exists || doc.data() == null) return null;
    return doc.data();
  }

  // ═══════════════════════════════════════════════════════════
  // ALERTS
  // ═══════════════════════════════════════════════════════════

  @override
  Future<List<AlertEntity>> getAlerts(String userId) async {
    final snapshot = await _firestoreService.alertsRef(userId).get();
    return snapshot.docs.map((d) => _alertFromDoc(d.data())).toList();
  }

  @override
  Stream<List<AlertEntity>> watchAlerts(String userId) {
    return _firestoreService
        .alertsRef(userId)
        .orderBy(FirebaseConstants.fieldCreatedAt, descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => _alertFromDoc(d.data())).toList());
  }

  @override
  Future<AlertEntity> createAlert({
    required String userId,
    required String vehicleId,
    required String busName,
    required double radiusKm,
  }) async {
    final alertId = _firestoreService.alertsRef(userId).doc().id;
    final now = DateTime.now();

    final alert = AlertEntity(
      alertId: alertId,
      vehicleId: vehicleId,
      busName: busName,
      radiusKm: radiusKm,
      isActive: true,
      createdAt: now,
    );

    await _firestoreService.alertsRef(userId).doc(alertId).set({
      'alertId': alertId,
      'vehicleId': vehicleId,
      'busName': busName,
      'radiusKm': radiusKm,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return alert;
  }

  @override
  Future<void> updateAlert(String userId, AlertEntity alert) async {
    await _firestoreService.alertsRef(userId).doc(alert.alertId).update({
      'isActive': alert.isActive,
      'radiusKm': alert.radiusKm,
      'lastTriggeredAt': alert.lastTriggeredAt != null
          ? Timestamp.fromDate(alert.lastTriggeredAt!)
          : null,
    });
  }

  @override
  Future<void> deleteAlert(String userId, String alertId) async {
    await _firestoreService.alertsRef(userId).doc(alertId).delete();
  }

  // ═══════════════════════════════════════════════════════════
  // MAPPERS
  // ═══════════════════════════════════════════════════════════

  VehicleEntity _vehicleFromDoc(Map<String, dynamic> data) {
    LocationPoint? location;
    if (data['location'] != null) {
      final loc = data['location'] as Map<String, dynamic>;
      location = LocationPoint(
        latitude: (loc['latitude'] as num).toDouble(),
        longitude: (loc['longitude'] as num).toDouble(),
      );
    }

    return VehicleEntity(
      vehicleId: data['vehicleId'] ?? '',
      busName: data['busName'] ?? '',
      busNumber: data['busNumber'] ?? '',
      busType: data['busType'] ?? 'others',
      seatCapacity: (data['seatCapacity'] as num?)?.toInt() ?? 0,
      driverId: data['driverId'] ?? '',
      isActive: data['isActive'] ?? false,
      location: location,
      geohash: data['geohash'],
      currentTripId: data['currentTripId'],
      currentRouteId: data['currentRouteId'],
      state: data['state'],
      district: data['district'],
      city: data['city'],
    );
  }

  AlertEntity _alertFromDoc(Map<String, dynamic> data) {
    return AlertEntity(
      alertId: data['alertId'] ?? '',
      vehicleId: data['vehicleId'] ?? '',
      busName: data['busName'] ?? '',
      radiusKm: (data['radiusKm'] as num?)?.toDouble() ?? 2.0,
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastTriggeredAt: (data['lastTriggeredAt'] as Timestamp?)?.toDate(),
    );
  }
}
