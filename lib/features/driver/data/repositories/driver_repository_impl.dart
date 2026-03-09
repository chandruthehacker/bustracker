import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:bustracker/core/constants/firebase_constants.dart';
import 'package:bustracker/core/constants/app_constants.dart';
import 'package:bustracker/core/utils/geo_utils.dart';
import 'package:bustracker/core/utils/location_point.dart';
import 'package:bustracker/core/errors/app_exception.dart';
import 'package:bustracker/services/firestore_service.dart';
import 'package:bustracker/services/realtime_db_service.dart';
import 'package:bustracker/features/driver/domain/entities/vehicle.dart';
import 'package:bustracker/features/driver/domain/entities/route.dart';
import 'package:bustracker/features/driver/domain/entities/trip.dart';
import 'package:bustracker/features/driver/domain/repositories/driver_repository.dart';

// ignore: implementation_imports
import 'package:firebase_core/firebase_core.dart' show FirebaseException;

class DriverRepositoryImpl implements DriverRepository {
  final FirestoreService _firestoreService;
  final RealtimeDbService _realtimeDbService;

  DriverRepositoryImpl({
    required FirestoreService firestoreService,
    required RealtimeDbService realtimeDbService,
  })  : _firestoreService = firestoreService,
        _realtimeDbService = realtimeDbService;

  // ═══════════════════════════════════════════════════════════
  // VEHICLE
  // ═══════════════════════════════════════════════════════════

  @override
  Future<VehicleEntity?> getVehicle(String vehicleId) async {
    try {
      final doc = await _firestoreService.getDocument(
        FirebaseConstants.vehiclesCollection,
        vehicleId,
      );
      if (!doc.exists || doc.data() == null) return null;
      return _vehicleFromDoc(doc.data()!);
    } on FirebaseException catch (e) {
      throw DatabaseException(
        e.message ?? 'Failed to fetch vehicle details',
        code: e.code,
      );
    } catch (e) {
      throw DatabaseException.unknown('Failed to load vehicle: ${friendlyErrorMessage(e)}');
    }
  }

  @override
  Stream<VehicleEntity?> watchVehicle(String vehicleId) {
    return _firestoreService
        .documentStream(FirebaseConstants.vehiclesCollection, vehicleId)
        .map((doc) {
      if (!doc.exists || doc.data() == null) return null;
      return _vehicleFromDoc(doc.data()!);
    });
  }

  @override
  Future<void> updateVehicle(VehicleEntity vehicle) async {
    await _firestoreService.setDocument(
      FirebaseConstants.vehiclesCollection,
      vehicle.vehicleId,
      {
        'vehicleId': vehicle.vehicleId,
        'busName': vehicle.busName,
        'busNumber': vehicle.busNumber,
        'busType': vehicle.busType,
        'seatCapacity': vehicle.seatCapacity,
        'driverId': vehicle.driverId,
        'isActive': vehicle.isActive,
        if (vehicle.state != null) 'state': vehicle.state,
        if (vehicle.district != null) 'district': vehicle.district,
        if (vehicle.city != null) 'city': vehicle.city,
      },
      merge: true,
    );
  }

  // ═══════════════════════════════════════════════════════════
  // ROUTES
  // ═══════════════════════════════════════════════════════════

  @override
  Future<List<RouteEntity>> getDriverRoutes(String driverId) async {
    final snapshot = await _firestoreService.routesRef
        .where(FirebaseConstants.fieldDriverId, isEqualTo: driverId)
        .orderBy(FirebaseConstants.fieldCreatedAt, descending: true)
        .get();
    return snapshot.docs.map((d) => _routeFromDoc(d.data())).toList();
  }

  @override
  Stream<List<RouteEntity>> watchDriverRoutes(String driverId) {
    return _firestoreService.routesRef
        .where(FirebaseConstants.fieldDriverId, isEqualTo: driverId)
        .orderBy(FirebaseConstants.fieldCreatedAt, descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => _routeFromDoc(d.data())).toList());
  }

  @override
  Future<RouteEntity> createRoute(RouteEntity route) async {
    try {
      final routeId = route.routeId.isEmpty
          ? _firestoreService.generateId(FirebaseConstants.routesCollection)
          : route.routeId;

      final data = _routeToDoc(route.copyWith(routeId: routeId));
      data[FirebaseConstants.fieldCreatedAt] = FieldValue.serverTimestamp();

      await _firestoreService.setDocument(
        FirebaseConstants.routesCollection,
        routeId,
        data,
      );

      return route.copyWith(routeId: routeId);
    } on FirebaseException catch (e) {
      throw DatabaseException(
        e.message ?? 'Failed to create route',
        code: e.code,
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException.unknown('Failed to save route: ${friendlyErrorMessage(e)}');
    }
  }

  @override
  Future<void> updateRoute(RouteEntity route) async {
    try {
      final data = _routeToDoc(route);
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _firestoreService.updateDocument(
        FirebaseConstants.routesCollection,
        route.routeId,
        data,
      );
    } on FirebaseException catch (e) {
      throw DatabaseException(
        e.message ?? 'Failed to update route',
        code: e.code,
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException.unknown('Failed to update route: ${friendlyErrorMessage(e)}');
    }
  }

  @override
  Future<void> deleteRoute(String routeId) async {
    try {
      await _firestoreService.deleteDocument(
        FirebaseConstants.routesCollection,
        routeId,
      );
    } on FirebaseException catch (e) {
      throw DatabaseException(
        e.message ?? 'Failed to delete route',
        code: e.code,
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException.unknown('Failed to delete route: ${friendlyErrorMessage(e)}');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // TRIPS
  // ═══════════════════════════════════════════════════════════

  @override
  Future<TripEntity> startTrip({
    required String routeId,
    required String vehicleId,
    required String driverId,
    required double startLat,
    required double startLng,
  }) async {
    // 1. Check no active trip already exists
    final existing = await getActiveTrip(driverId);
    if (existing != null) throw TripException.alreadyActive();

    // 2. Validate driver is near route start
    final routeDoc = await _firestoreService.getDocument(
      FirebaseConstants.routesCollection,
      routeId,
    );
    if (!routeDoc.exists) throw TripException.noRoute();
    final routeData = routeDoc.data()!;
    final startLocation = routeData['startLocation'] as Map<String, dynamic>;
    final routeStartLat = (startLocation['latitude'] as num).toDouble();
    final routeStartLng = (startLocation['longitude'] as num).toDouble();

    final distanceMeters = GeoUtils.haversineDistanceMeters(
      startLat,
      startLng,
      routeStartLat,
      routeStartLng,
    );

    if (distanceMeters > AppConstants.tripStartProximityMeters) {
      throw LocationException.tooFarFromStart();
    }

    // 3. Create trip document
    final tripId =
        _firestoreService.generateId(FirebaseConstants.tripsCollection);
    final now = DateTime.now();

    final trip = TripEntity(
      tripId: tripId,
      routeId: routeId,
      vehicleId: vehicleId,
      driverId: driverId,
      status: AppConstants.tripActive,
      startedAt: now,
    );

    await _firestoreService.setDocument(
      FirebaseConstants.tripsCollection,
      tripId,
      {
        'tripId': tripId,
        'routeId': routeId,
        'vehicleId': vehicleId,
        'driverId': driverId,
        'status': AppConstants.tripActive,
        'startedAt': FieldValue.serverTimestamp(),
        'startLocation': {'latitude': startLat, 'longitude': startLng},
      },
    );

    // 4. Update vehicle with current trip
    await _firestoreService.updateDocument(
      FirebaseConstants.vehiclesCollection,
      vehicleId,
      {
        FirebaseConstants.fieldCurrentTripId: tripId,
        FirebaseConstants.fieldCurrentRouteId: routeId,
        FirebaseConstants.fieldIsActive: true,
      },
    );

    return trip;
  }

  @override
  Future<void> pauseTrip(String tripId) async {
    await _firestoreService.updateDocument(
      FirebaseConstants.tripsCollection,
      tripId,
      {
        'status': AppConstants.tripPaused,
        'pausedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  @override
  Future<void> resumeTrip(String tripId) async {
    await _firestoreService.updateDocument(
      FirebaseConstants.tripsCollection,
      tripId,
      {
        'status': AppConstants.tripActive,
        'resumedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  @override
  Future<void> endTrip(String tripId, String vehicleId) async {
    try {
      // Use a batch to ensure atomicity — both updates succeed or neither does
      await _firestoreService.runBatch((batch) {
        final tripRef = _firestoreService.instance
            .collection(FirebaseConstants.tripsCollection)
            .doc(tripId);
        batch.update(tripRef, {
          'status': AppConstants.tripCompleted,
          'completedAt': FieldValue.serverTimestamp(),
        });

        final vehicleRef = _firestoreService.instance
            .collection(FirebaseConstants.vehiclesCollection)
            .doc(vehicleId);
        batch.update(vehicleRef, {
          FirebaseConstants.fieldCurrentTripId: null,
          FirebaseConstants.fieldCurrentRouteId: null,
          FirebaseConstants.fieldIsActive: false,
        });
      });

      // Remove live location from RTDB (best-effort, ok if fails)
      await _realtimeDbService.removeLiveLocation(vehicleId);
    } on FirebaseException catch (e) {
      throw DatabaseException(
        e.message ?? 'Failed to end trip',
        code: e.code,
      );
    } catch (e) {
      if (e is AppException) rethrow;
      throw DatabaseException.unknown('Failed to end trip: ${friendlyErrorMessage(e)}');
    }
  }

  @override
  Future<TripEntity?> getActiveTrip(String driverId) async {
    final snapshot = await _firestoreService.tripsRef
        .where(FirebaseConstants.fieldDriverId, isEqualTo: driverId)
        .where(FirebaseConstants.fieldStatus, isEqualTo: AppConstants.tripActive)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      // Also check for paused trips
      final pausedSnap = await _firestoreService.tripsRef
          .where(FirebaseConstants.fieldDriverId, isEqualTo: driverId)
          .where(FirebaseConstants.fieldStatus, isEqualTo: AppConstants.tripPaused)
          .limit(1)
          .get();
      if (pausedSnap.docs.isEmpty) return null;
      return _tripFromDoc(pausedSnap.docs.first.data());
    }

    return _tripFromDoc(snapshot.docs.first.data());
  }

  @override
  Stream<TripEntity?> watchActiveTrip(String driverId) {
    return _firestoreService.tripsRef
        .where(FirebaseConstants.fieldDriverId, isEqualTo: driverId)
        .where(FirebaseConstants.fieldStatus, whereIn: [
          AppConstants.tripActive,
          AppConstants.tripPaused,
        ])
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      return _tripFromDoc(snap.docs.first.data());
    });
  }

  @override
  Future<List<TripEntity>> getTripHistory(String driverId,
      {int limit = 20}) async {
    final snapshot = await _firestoreService.tripsRef
        .where(FirebaseConstants.fieldDriverId, isEqualTo: driverId)
        .orderBy('startedAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs.map((d) => _tripFromDoc(d.data())).toList();
  }

  // ═══════════════════════════════════════════════════════════
  // LIVE LOCATION
  // ═══════════════════════════════════════════════════════════

  @override
  Future<void> publishLocation({
    required String vehicleId,
    required String driverId,
    required String tripId,
    required double latitude,
    required double longitude,
    required double heading,
    required double speed,
  }) async {
    // 1. Write to RTDB (every 3-5 seconds)
    await _realtimeDbService.updateLiveLocation(
      vehicleId: vehicleId,
      driverId: driverId,
      tripId: tripId,
      latitude: latitude,
      longitude: longitude,
      heading: heading,
      speed: speed,
    );

    // 2. Update Firestore vehicle geohash (throttled — caller manages throttle)
    final geohash = GeoUtils.encodeGeohash(latitude, longitude);
    await _firestoreService.updateDocument(
      FirebaseConstants.vehiclesCollection,
      vehicleId,
      {
        'location': {'latitude': latitude, 'longitude': longitude},
        FirebaseConstants.fieldGeohash: geohash,
      },
    );
  }

  @override
  Future<void> stopPublishing(String vehicleId) async {
    await _realtimeDbService.setInactive(vehicleId);
  }

  // ── User Profile ────────────────────────────────────────────
  @override
  Future<void> updateUserProfile(
      String uid, Map<String, dynamic> data) async {
    await _firestoreService.instance
        .collection(FirebaseConstants.usersCollection)
        .doc(uid)
        .update(data);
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

  RouteEntity _routeFromDoc(Map<String, dynamic> data) {
    final startLoc = data['startLocation'] as Map<String, dynamic>? ?? {};
    final endLoc = data['endLocation'] as Map<String, dynamic>? ?? {};
    final stops = (data['stops'] as List<dynamic>?)
            ?.map((s) {
              final stop = s as Map<String, dynamic>;
              return LocationPoint(
                latitude: (stop['latitude'] as num).toDouble(),
                longitude: (stop['longitude'] as num).toDouble(),
                name: stop['name'] as String?,
              );
            })
            .toList() ??
        [];

    return RouteEntity(
      routeId: data['routeId'] ?? '',
      vehicleId: data['vehicleId'] ?? '',
      driverId: data['driverId'] ?? '',
      name: data['name'] ?? '',
      startLocation: LocationPoint(
        latitude: (startLoc['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (startLoc['longitude'] as num?)?.toDouble() ?? 0.0,
        name: startLoc['name'] as String?,
      ),
      stops: stops,
      endLocation: LocationPoint(
        latitude: (endLoc['latitude'] as num?)?.toDouble() ?? 0.0,
        longitude: (endLoc['longitude'] as num?)?.toDouble() ?? 0.0,
        name: endLoc['name'] as String?,
      ),
      encodedPolyline: data['encodedPolyline'] ?? '',
      distanceMeters: (data['distanceMeters'] as num?)?.toInt() ?? 0,
      durationSeconds: (data['durationSeconds'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> _routeToDoc(RouteEntity route) {
    return {
      'routeId': route.routeId,
      'vehicleId': route.vehicleId,
      'driverId': route.driverId,
      'name': route.name,
      'startLocation': {
        'latitude': route.startLocation.latitude,
        'longitude': route.startLocation.longitude,
        if (route.startLocation.name != null) 'name': route.startLocation.name,
      },
      'endLocation': {
        'latitude': route.endLocation.latitude,
        'longitude': route.endLocation.longitude,
        if (route.endLocation.name != null) 'name': route.endLocation.name,
      },
      'stops': route.stops
          .map((s) => {
                'latitude': s.latitude,
                'longitude': s.longitude,
                if (s.name != null) 'name': s.name,
              })
          .toList(),
      'encodedPolyline': route.encodedPolyline,
      'distanceMeters': route.distanceMeters,
      'durationSeconds': route.durationSeconds,
    };
  }

  TripEntity _tripFromDoc(Map<String, dynamic> data) {
    return TripEntity(
      tripId: data['tripId'] ?? '',
      routeId: data['routeId'] ?? '',
      vehicleId: data['vehicleId'] ?? '',
      driverId: data['driverId'] ?? '',
      status: data['status'] ?? 'completed',
      startedAt: (data['startedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      pausedAt: (data['pausedAt'] as Timestamp?)?.toDate(),
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
    );
  }
}
