import 'dart:async';
import 'dart:developer' as dev;
import 'package:firebase_database/firebase_database.dart';
import 'package:bustracker/core/constants/firebase_constants.dart';

/// Service for Realtime Database operations — specifically live GPS tracking.
///
/// RTDB is used instead of Firestore for live locations because:
/// 1. GPS updates happen every 3-5 seconds → RTDB costs by bandwidth, not per-write
/// 2. Simple key-value reads (no complex queries needed)
/// 3. Lower latency for real-time data propagation
class RealtimeDbService {
  final FirebaseDatabase _database;

  RealtimeDbService({FirebaseDatabase? database})
      : _database = database ?? FirebaseDatabase.instance;

  /// Reference to `/liveLocations/{vehicleId}`
  DatabaseReference _locationRef(String vehicleId) =>
      _database.ref('${FirebaseConstants.liveLocationsPath}/$vehicleId');

  // ── Driver: Publish GPS ──────────────────────────────────────

  /// Write the driver's current GPS position to RTDB.
  ///
  /// Called every 3-5 seconds during an active trip.
  /// Overwrites previous data (no history accumulation — keeps cost low).
  Future<void> updateLiveLocation({
    required String vehicleId,
    required String driverId,
    required String tripId,
    required double latitude,
    required double longitude,
    required double heading,
    required double speed,
  }) async {
    try {
      await _locationRef(vehicleId).set({
        'latitude': latitude,
        'longitude': longitude,
        'heading': heading,
        'speed': speed,
        'timestamp': ServerValue.timestamp,
        'driverId': driverId,
        'tripId': tripId,
        'isActive': true,
      });
    } catch (e) {
      dev.log('RTDB updateLiveLocation failed: $e', name: 'RealtimeDbService');
      // Re-throw so caller can decide how to handle
      rethrow;
    }
  }

  /// Mark vehicle as inactive (trip ended/paused).
  Future<void> setInactive(String vehicleId) async {
    try {
      // Only update if the node still exists (may have been removed already)
      final snapshot = await _locationRef(vehicleId).get();
      if (snapshot.value == null) return;
      await _locationRef(vehicleId).update({
        'isActive': false,
        'speed': 0,
        'timestamp': ServerValue.timestamp,
      });
    } catch (e) {
      dev.log('RTDB setInactive failed: $e', name: 'RealtimeDbService');
      // Non-critical — best effort
    }
  }

  /// Remove live location entirely (trip completed).
  Future<void> removeLiveLocation(String vehicleId) async {
    try {
      await _locationRef(vehicleId).remove();
    } catch (e) {
      dev.log('RTDB removeLiveLocation failed: $e', name: 'RealtimeDbService');
      // Non-critical — node will expire/be overwritten
    }
  }

  // ── Passenger: Subscribe to GPS ──────────────────────────────

  /// Listen to real-time location updates for a specific vehicle.
  ///
  /// Returns a stream of location data maps. Each emission contains:
  /// `{latitude, longitude, heading, speed, timestamp, driverId, tripId, isActive}`
  Stream<Map<String, dynamic>?> watchVehicleLocation(String vehicleId) {
    return _locationRef(vehicleId).onValue.map((event) {
      if (event.snapshot.value == null) return null;
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      return data;
    }).handleError((e) {
      dev.log('RTDB watchVehicleLocation error: $e', name: 'RealtimeDbService');
    });
  }

  /// Listen to ALL active live locations (for admin dashboard).
  Stream<Map<String, Map<String, dynamic>>> watchAllLocations() {
    return _database
        .ref(FirebaseConstants.liveLocationsPath)
        .onValue
        .map((event) {
      if (event.snapshot.value == null) return <String, Map<String, dynamic>>{};
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      return data.map((key, value) =>
          MapEntry(key, Map<String, dynamic>.from(value as Map)));
    }).handleError((e) {
      dev.log('RTDB watchAllLocations error: $e', name: 'RealtimeDbService');
    });
  }

  /// Get a one-shot read of a vehicle's location.
  Future<Map<String, dynamic>?> getVehicleLocation(String vehicleId) async {
    try {
      final snapshot = await _locationRef(vehicleId).get();
      if (snapshot.value == null) return null;
      return Map<String, dynamic>.from(snapshot.value as Map);
    } catch (e) {
      dev.log('RTDB getVehicleLocation failed: $e', name: 'RealtimeDbService');
      return null;
    }
  }
}
